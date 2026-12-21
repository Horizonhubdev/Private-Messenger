import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:private_messenger/services/backend.dart';
import 'package:private_messenger/services/call_repository.dart';

class CallScreen extends StatefulWidget {
  const CallScreen({super.key, required this.callId, required this.conversationId, required this.peerName, required this.video, required this.incoming});
  final String callId;
  final String conversationId;
  final String peerName;
  final bool video;
  final bool incoming;
  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  RTCPeerConnection? _peer;
  MediaStream? _localStream;
  StreamSubscription<List<Map<String, dynamic>>>? _signalSubscription;
  final List<RTCIceCandidate> _pendingCandidates = [];
  final Set<String> _processedSignalIds = {};
  bool _ready = false;
  bool _muted = false;
  bool _cameraOff = false;
  bool _ending = false;
  String? _error;

  @override
  void initState() { super.initState(); unawaited(_initializeCall()); }

  Future<void> _initializeCall() async {
    try {
      await _localRenderer.initialize();
      await _remoteRenderer.initialize();
      if (widget.incoming) await CallRepository.acceptCall(widget.callId);
      List<Map<String, dynamic>> iceServers;
      try {
        iceServers = await CallRepository.getIceServers();
      } catch (_) {
        iceServers = [{'urls': 'stun:stun.l.google.com:19302'}];
        if (mounted) setState(() => _error = 'TURN is not configured. Direct calls may fail on restrictive networks.');
      }
      final peer = await createPeerConnection({'sdpSemantics': 'unified-plan', 'iceServers': iceServers});
      _peer = peer;
      final local = await navigator.mediaDevices.getUserMedia({'audio': true, 'video': widget.video ? {'facingMode': 'user'} : false});
      _localStream = local;
      _localRenderer.srcObject = local;
      for (final track in local.getTracks()) { await peer.addTrack(track, local); }
      peer.onTrack = (event) {
        if (event.streams.isNotEmpty) { _remoteRenderer.srcObject = event.streams.first; if (mounted) setState(() {}); }
      };
      peer.onIceCandidate = (candidate) {
        if (candidate.candidate != null) unawaited(CallRepository.sendSignal(callId: widget.callId, kind: 'ice', payload: {'candidate': candidate.toMap()}));
      };
      _signalSubscription = CallRepository.watchSignals(widget.callId).listen((rows) {
        for (final row in rows) {
          final signalId = row['id'] as String?;
          if (signalId == null || !_processedSignalIds.add(signalId)) continue;
          if (row['sender_id'] == null || row['sender_id'] == Backend.currentUserId) continue;
          unawaited(_handleSignal(row));
        }
      }, onError: (_) { if (mounted) setState(() => _error = 'Call signaling disconnected.'); });
      if (!widget.incoming) {
        final offer = await peer.createOffer();
        await peer.setLocalDescription(offer);
        await CallRepository.sendSignal(callId: widget.callId, kind: 'offer', payload: {'sdp': offer.sdp, 'type': offer.type});
      }
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not start media. Check microphone/camera permissions and call configuration.');
    }
  }

  Future<void> _handleSignal(Map<String, dynamic> row) async {
    final kind = row['signal_kind'] as String?;
    final payload = Map<String, dynamic>.from((row['payload'] as Map?) ?? const {});
    final peer = _peer;
    if (peer == null) return;
    try {
      if (kind == 'offer' && widget.incoming) {
        await peer.setRemoteDescription(RTCSessionDescription(payload['sdp'] as String?, payload['type'] as String?));
        await _flushCandidates(peer);
        final answer = await peer.createAnswer();
        await peer.setLocalDescription(answer);
        await CallRepository.sendSignal(callId: widget.callId, kind: 'answer', payload: {'sdp': answer.sdp, 'type': answer.type});
      } else if (kind == 'answer' && !widget.incoming) {
        await peer.setRemoteDescription(RTCSessionDescription(payload['sdp'] as String?, payload['type'] as String?));
        await _flushCandidates(peer);
      } else if (kind == 'ice') {
        final data = Map<String, dynamic>.from((payload['candidate'] as Map?) ?? const {});
        final candidate = RTCIceCandidate(data['candidate'] as String?, data['sdpMid'] as String?, data['sdpMLineIndex'] as int?);
        final remoteDescription = await peer.getRemoteDescription();
        if (remoteDescription == null) { _pendingCandidates.add(candidate); } else { await peer.addCandidate(candidate); }
      } else if (kind == 'end' && mounted) { Navigator.of(context).maybePop(); }
    } catch (_) { if (mounted) setState(() => _error = 'Could not negotiate the call. Try again on a stable network.'); }
  }

  Future<void> _flushCandidates(RTCPeerConnection peer) async {
    for (final candidate in _pendingCandidates) { await peer.addCandidate(candidate); }
    _pendingCandidates.clear();
  }
  Future<void> _endCall() async {
    if (_ending) return;
    setState(() => _ending = true);
    try { await CallRepository.sendSignal(callId: widget.callId, kind: 'end'); await CallRepository.endCall(widget.callId); } catch (_) {}
    if (mounted) Navigator.of(context).maybePop();
  }
  void _toggleMute() { for (final track in _localStream?.getAudioTracks() ?? <MediaStreamTrack>[]) { track.enabled = _muted; } setState(() => _muted = !_muted); }
  void _toggleCamera() { for (final track in _localStream?.getVideoTracks() ?? <MediaStreamTrack>[]) { track.enabled = _cameraOff; } setState(() => _cameraOff = !_cameraOff); }

  @override
  void dispose() {
    _signalSubscription?.cancel();
    final peer = _peer; if (peer != null) unawaited(peer.close());
    final local = _localStream; if (local != null) unawaited(local.dispose());
    unawaited(_localRenderer.dispose()); unawaited(_remoteRenderer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF111827),
    appBar: AppBar(backgroundColor: const Color(0xFF111827), foregroundColor: Colors.white, title: Text(widget.peerName)),
    body: SafeArea(child: Column(children: [
      Expanded(child: Stack(fit: StackFit.expand, children: [
        if (widget.video && _remoteRenderer.srcObject != null) RTCVideoView(_remoteRenderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)
        else const Center(child: Icon(Icons.account_circle_rounded, size: 120, color: Colors.white70)),
        if (widget.video && _localRenderer.srcObject != null) Positioned(right: 16, top: 16, width: 110, height: 160, child: ClipRRect(borderRadius: BorderRadius.circular(14), child: RTCVideoView(_localRenderer, mirror: true, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover))),
        if (!_ready && _error == null) const Center(child: CircularProgressIndicator()),
        if (_error != null) Positioned(left: 20, right: 20, bottom: 20, child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white))),
      ])),
      Padding(padding: const EdgeInsets.all(24), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        IconButton.filledTonal(onPressed: _toggleMute, icon: Icon(_muted ? Icons.mic_off : Icons.mic), tooltip: _muted ? 'Unmute' : 'Mute'),
        if (widget.video) IconButton.filledTonal(onPressed: _toggleCamera, icon: Icon(_cameraOff ? Icons.videocam_off : Icons.videocam), tooltip: _cameraOff ? 'Turn camera on' : 'Turn camera off'),
        IconButton.filled(onPressed: _ending ? null : _endCall, style: IconButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), icon: const Icon(Icons.call_end), tooltip: 'End call'),
      ])),
    ])),
  );
}
