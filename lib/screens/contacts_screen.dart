import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact_with_status.dart';
import '../services/auth_service.dart';
import '../services/presence_service.dart';
import '../services/call_service.dart';
import 'login_screen.dart';
import 'video_call_screen.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<ContactWithStatus> _users = [];
  bool _loading = true;
  String? _errorMessage;
  StreamSubscription? _incomingCallSub;
  final Set<String> _shownIncomingCallIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<AuthService>().loadUserPhoneIfNeeded();
      if (!mounted) return;
      _incomingCallSub?.cancel();
      _listenIncomingCalls();
      _loadUsers();
    });
  }

  @override
  void dispose() {
    _incomingCallSub?.cancel();
    super.dispose();
  }

  void _listenIncomingCalls() {
    final myPhone = context.read<AuthService>().currentUserPhone;
    if (myPhone == null || myPhone.isEmpty) {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Your account has no phone number. You cannot receive video calls. Sign out and sign up again with a phone number.',
                ),
                duration: Duration(seconds: 5),
              ),
            );
          }
        });
      }
      return;
    }
    final callService = context.read<CallService>();
    _incomingCallSub = callService.watchIncomingCalls(myPhone).listen(
      (snap) {
        if (!mounted || snap.docs.isEmpty) return;
        final doc = snap.docs.first;
        final data = doc.data() as Map<String, dynamic>?;
        if (data == null) return;
        final channelId = data['channelId'] as String?;
        if (channelId == null || _shownIncomingCallIds.contains(channelId)) return;
        _shownIncomingCallIds.add(channelId);
        final callerName = data['callerName'] as String? ?? 'Someone';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showIncomingCallDialog(channelId, callerName);
        });
      },
      onError: (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Connection problem. Check internet for incoming calls.'),
              backgroundColor: Colors.orange[700],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      },
    );
  }

  void _showIncomingCallDialog(String channelId, String callerName) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withOpacity(0.3),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Icon(Icons.videocam, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 20),
            const Text(
              'Incoming Video Call',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              callerName,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      await context.read<CallService>().endCall(channelId);
                    },
                    icon: const Icon(Icons.call_end, color: Colors.red),
                    label: const Text('Decline', style: TextStyle(color: Colors.red)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      final callService = context.read<CallService>();
                      await callService.acceptCall(channelId);
                      if (!mounted) return;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => VideoCallScreen(
                            channelId: channelId,
                            isCaller: false,
                            calleeName: callerName,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.videocam),
                    label: const Text('Accept'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadUsers() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    final presence = context.read<PresenceService>();

    try {
      final list = await presence.getAllRegisteredUsers();
      final users = list
          .map((u) => ContactWithStatus(
                displayName: u['displayName'] as String? ?? 'Unknown',
                phoneNumber: u['phoneNumber'] as String? ?? '',
                isActive: u['isActive'] == true,
              ))
          .where((c) => c.phoneNumber.isNotEmpty)
          .toList();

      if (mounted) {
        setState(() {
          _users = users;
          _loading = false;
          _errorMessage = null;
        });
      }
    } catch (e, stack) {
      final msg = e.toString().toLowerCase();
      final isPermissionDenied = msg.contains('permission_denied') ||
          msg.contains('permission-denied') ||
          msg.contains('PERMISSION_DENIED');
      if (mounted) {
        setState(() {
          _users = [];
          _loading = false;
          _errorMessage = isPermissionDenied
              ? 'Permission denied. Deploy Firestore rules: run "firebase deploy --only firestore:rules" from the video_call_app folder.'
              : 'Could not load users. Check internet and that Firestore is set up.';
        });
      }
      assert(() {
        // ignore: avoid_print
        print('_loadUsers error: $e\n$stack');
        return true;
      }());
    }
  }

  Future<void> _startVideoCall(ContactWithStatus contact) async {
    if (!contact.isActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('This contact is not active right now.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final callService = context.read<CallService>();
    try {
      final callerName = context.read<AuthService>().currentUser?.email ?? 'Someone';
      final channelId = await callService.createCall(
        contact.phoneNumber,
        contact.displayName,
        callerName: callerName,
      );

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            channelId: channelId,
            isCaller: true,
            calleeName: contact.displayName,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not start call: ${e.toString().replaceAll(RegExp(r'^Exception:?\s*'), '')}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeCount = _users.where((u) => u.isActive).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Call'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _loadUsers,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () async {
              final nav = Navigator.of(context);
              final presence = context.read<PresenceService>();
              presence.stopPresence();
              await context.read<AuthService>().signOut();
              if (!mounted) return;
              nav.pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUsers,
              child: _users.isEmpty
                  ? _buildEmptyState(theme)
                  : CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: activeCount > 0
                                        ? const Color(0xFF10B981).withOpacity(0.1)
                                        : Colors.grey.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: activeCount > 0
                                              ? const Color(0xFF10B981)
                                              : Colors.grey,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '$activeCount online',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: activeCount > 0
                                              ? const Color(0xFF10B981)
                                              : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${_users.length} contacts',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.all(12),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final c = _users[index];
                                return _ContactCard(
                                  contact: c,
                                  onCall: () => _startVideoCall(c),
                                );
                              },
                              childCount: _users.length,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height - 250,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 48),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.people_outline,
                size: 40,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _errorMessage != null ? 'Could not load users' : 'No other users yet',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                _errorMessage ??
                    'Only people who have signed up in this app appear here. Ask someone to register to see them.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _errorMessage != null ? Colors.red[700] : Colors.grey[600],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _loading ? null : _loadUsers,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final ContactWithStatus contact;
  final VoidCallback onCall;

  const _ContactCard({required this.contact, required this.onCall});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = contact.displayName.isNotEmpty
        ? contact.displayName[0].toUpperCase()
        : '?';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: contact.isActive ? onCall : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: contact.isActive
                          ? const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            )
                          : null,
                      color: contact.isActive ? null : Colors.grey[300],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: contact.isActive ? Colors.white : Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                  if (contact.isActive)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.displayName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      contact.isActive ? 'Online' : 'Offline',
                      style: TextStyle(
                        fontSize: 12,
                        color: contact.isActive
                            ? const Color(0xFF10B981)
                            : Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (contact.isActive)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF34D399)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.videocam, color: Colors.white, size: 22),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Offline',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
