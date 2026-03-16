/// Base URL for the video stream server (WebSocket and video_feed are derived from this).
const String streamBaseUrl =
    'https://b75d-2409-40f3-2a-ed83-9a7-470-601b-7b97.ngrok-free.app';

String get streamWsVideoUrl =>
    streamBaseUrl.replaceFirst(RegExp(r'^http'), 'ws') + '/ws/video';

String get streamVideoFeedUrl => streamBaseUrl + '/video_feed';
