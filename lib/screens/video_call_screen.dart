import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../config/stream_config.dart';
import '../services/call_service.dart';

/// Video call: sender streams camera to WebSocket; receiver shows HTTP video feed.
class VideoCallScreen extends StatefulWidget {
  final String channelId;
  final bool isCaller;
  final String calleeName;

  const VideoCallScreen({
    super.key,
    required this.channelId,
    required this.isCaller,
    required this.calleeName,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  StreamSubscription? _callSubscription;
  CameraController? _cameraController;
  WebSocketChannel? _wsChannel;
  WebViewController? _webViewController;
  Timer? _sendTimer;
  String? _cameraError;
  String? _wsError;
  String? _webViewError;
  bool _wsConnected = false;
  bool _useImageFallback = false;

  void _onWebViewError(String? msg) {
    if (mounted && msg != null && msg.isNotEmpty) {
      setState(() => _webViewError = msg);
    }
  }

  @override
  void initState() {
    super.initState();
    if (!widget.isCaller) {
      final ctrl = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted);
      ctrl.setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (e) => _onWebViewError(e.description),
        ),
      );
      // Browser-like User-Agent so ngrok serves the stream instead of an HTML interstitial.
      ctrl.loadRequest(
        Uri.parse(streamVideoFeedUrl),
        headers: const {'User-Agent': 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15'},
      );
      if (mounted) _webViewController = ctrl;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _listenToCallStatus();
      if (widget.isCaller) {
        _startSender();
      }
    });
  }

  void _listenToCallStatus() {
    final callService = context.read<CallService>();
    _callSubscription = callService.watchCall(widget.channelId).listen((snap) {
      if (!mounted) return;
      final data = snap.data() as Map<String, dynamic>?;
      final status = data?['status'] as String?;
      if (status == 'ended') {
        Navigator.of(context).pop();
      }
    });
  }

  Future<void> _startSender() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _cameraError = 'No camera (e.g. on simulator). Use a real device to send video.');
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        imageFormatGroup: ImageFormatGroup.jpeg,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraError = null;
      });

      final wsUrl = streamWsVideoUrl;
      try {
        final channel = WebSocketChannel.connect(Uri.parse(wsUrl));
        channel.stream.listen(
          (_) {},
          onError: (e) => _onWsError('$e'),
          onDone: () => _onWsDone(),
          cancelOnError: false,
        );
        if (mounted) setState(() { _wsChannel = channel; _wsConnected = true; _wsError = null; });

        const fps = 5;
        _sendTimer = Timer.periodic(Duration(milliseconds: 1000 ~/ fps), (_) => _sendFrame());
      } catch (e) {
        _onWsError('$e');
      }
    } on CameraException catch (e) {
      final msg = e.description ?? '${e.code}';
      setState(() => _cameraError = msg.contains('No camera') || msg.contains('simulator')
          ? 'No camera (e.g. on simulator). Use a real device to send video.'
          : msg);
    } catch (e) {
      final msg = '$e';
      setState(() => _cameraError = msg.contains('No camera') || msg.contains('simulator')
          ? 'No camera (e.g. on simulator). Use a real device to send video.'
          : msg);
    }
  }

  Future<void> _sendFrame() async {
    final controller = _cameraController;
    final channel = _wsChannel;
    if (controller == null || channel == null || !_wsConnected || !mounted) return;
    if (!controller.value.isInitialized) return;
    try {
      final file = await controller.takePicture();
      final bytes = await file.readAsBytes();
      channel.sink.add(bytes);
    } catch (_) {}
  }

  void _onWsError(String msg) {
    if (mounted) setState(() { _wsError = msg; _wsConnected = false; });
  }

  void _onWsDone() {
    if (mounted) setState(() { _wsConnected = false; });
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    _sendTimer = null;
    _wsChannel?.sink.close();
    _wsChannel = null;
    _cameraController?.dispose();
    _cameraController = null;
    _callSubscription?.cancel();
    super.dispose();
  }

  Future<void> _endCall() async {
    await context.read<CallService>().endCall(widget.channelId);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: Text(widget.isCaller ? 'Calling ${widget.calleeName}' : 'With ${widget.calleeName}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: widget.isCaller ? _buildSenderView() : _buildReceiverView(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: FilledButton.icon(
                onPressed: _endCall,
                icon: const Icon(Icons.call_end),
                label: const Text('End call'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSenderView() {
    if (_cameraError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.orange[300]),
              const SizedBox(height: 16),
              Text('Camera: $_cameraError', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[300])),
            ],
          ),
        ),
      );
    }
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: OverflowBox(
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _cameraController!.value.previewSize!.height,
                height: _cameraController!.value.previewSize!.width,
                child: CameraPreview(_cameraController!),
              ),
            ),
          ),
        ),
        if (_wsError != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text('Stream: $_wsError', style: const TextStyle(color: Colors.orange, fontSize: 12)),
              ),
            ),
          )
        else if (!_wsConnected && _wsChannel == null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.all(12.0),
                child: Text('Connecting to stream…', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openFeedInBrowser() async {
    final uri = Uri.parse(streamVideoFeedUrl);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildReceiverView() {
    if (_webViewError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off, size: 48, color: Colors.orange[300]),
              const SizedBox(height: 16),
              Text('Feed load error: $_webViewError', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[300], fontSize: 12)),
              const SizedBox(height: 8),
              Text('Ensure the stream server is running and reachable.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _openFeedInBrowser,
                icon: const Icon(Icons.open_in_browser, size: 20),
                label: const Text('Open stream in browser'),
              ),
            ],
          ),
        ),
      );
    }
    // Fallback: show polling image (works when WebView is black/broken on iOS)
    if (_useImageFallback) return _buildReceiverImageFallback();
    final controller = _webViewController;
    if (controller == null) return const Center(child: CircularProgressIndicator(color: Colors.white));
    return Stack(
      fit: StackFit.expand,
      children: [
        WebViewWidget(controller: controller),
        Positioned(
          left: 0,
          right: 0,
          bottom: 16,
          child: Center(
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: _openFeedInBrowser,
                      icon: const Icon(Icons.open_in_browser, size: 18, color: Colors.white70),
                      label: const Text('Open in browser', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => setState(() => _useImageFallback = true),
                      icon: const Icon(Icons.image, size: 18, color: Colors.white70),
                      label: const Text('Try image fallback', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReceiverImageFallback() {
    return _ReceiverImageFallback(feedUrl: streamVideoFeedUrl, onOpenInBrowser: _openFeedInBrowser);
  }
}

/// Polling image fallback when WebView shows black (e.g. iOS simulator).
class _ReceiverImageFallback extends StatefulWidget {
  final String feedUrl;
  final VoidCallback onOpenInBrowser;

  const _ReceiverImageFallback({required this.feedUrl, required this.onOpenInBrowser});

  @override
  State<_ReceiverImageFallback> createState() => _ReceiverImageFallbackState();
}

class _ReceiverImageFallbackState extends State<_ReceiverImageFallback> {
  int _tick = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() => _tick++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final url = '${widget.feedUrl}${widget.feedUrl.contains('?') ? '&' : '?'}t=$_tick';
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: Image.network(
            url,
            fit: BoxFit.contain,
            loadingBuilder: (_, child, progress) {
              if (progress == null) return child;
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            },
            errorBuilder: (_, __, ___) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.broken_image, size: 48, color: Colors.grey[600]),
                  const SizedBox(height: 12),
                  Text('No frame yet', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: widget.onOpenInBrowser,
                    icon: const Icon(Icons.open_in_browser, size: 18),
                    label: const Text('Open in browser'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
