import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart' as audioplayers;

import '../services/upload_service.dart';

class PlayerState extends ChangeNotifier {
  final audioplayers.AudioPlayer _audioPlayer = audioplayers.AudioPlayer();
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  String? _fileName;
  Uint8List? _currentBytes;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  PlayerState() {
    _subscriptions.add(_audioPlayer.onPlayerComplete.listen((_) {
      _isPlaying = false;
      _position = _duration;
      notifyListeners();
    }));

    _subscriptions.add(_audioPlayer.onDurationChanged.listen((newDuration) {
      _duration = newDuration;
      notifyListeners();
    }));

    _subscriptions.add(_audioPlayer.onPositionChanged.listen((position) {
      _position = position;
      notifyListeners();
    }));

    _subscriptions.add(_audioPlayer.onPlayerStateChanged.listen((state) {
      final playing = state == audioplayers.PlayerState.playing;
      if (_isPlaying != playing) {
        _isPlaying = playing;
        notifyListeners();
      }
    }));
  }

  String? get fileName => _fileName;
  Duration get duration => _duration;
  Duration get position => _position;

  String get trackTitle {
    if (_fileName == null) return 'No file loaded';
    String title = _fileName!.replaceAll('.mp3', '');
    if (title.length > 50) {
      return '${title.substring(0, 50)}...';
    }
    return title;
  }

  double get progressFraction =>
      (_duration.inMilliseconds > 0)
          ? (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0)
          : 0.0;

  String get positionLabel => _formatDuration(_position);
  String get durationLabel => _formatDuration(_duration);

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;

  double _volume = 0.8; // 0.0 – 1.0
  bool _isMuted = false;

  double get volume => _volume;
  bool get isMuted => _isMuted;
  double get effectiveVolume => _isMuted ? 0.0 : _volume;

  Future<void> loadLocalFile(String fileName, Uint8List bytes) async {
    final dataUri = Uri.dataFromBytes(bytes, mimeType: 'audio/mpeg').toString();
    await _audioPlayer.setSource(audioplayers.UrlSource(dataUri));
    _fileName = fileName;
    _currentBytes = bytes;
    _position = Duration.zero;
    await _audioPlayer.setVolume(effectiveVolume);
    await _audioPlayer.resume();
    _isPlaying = true;
    notifyListeners();
  }

  Future<void> loadWebUrl(String url, String fileName) async {
    await _audioPlayer.setSource(audioplayers.UrlSource(url));
    _fileName = fileName;
    _currentBytes = null;
    _position = Duration.zero;
    await _audioPlayer.setVolume(effectiveVolume);
    await _audioPlayer.resume();
    _isPlaying = true;
    notifyListeners();
  }

  Future<void> uploadCurrentTrack(int ownerId) async {
    if (_currentBytes == null || _fileName == null) return;
    await UploadService.uploadTrack(
      _currentBytes!,
      _fileName!,
      ownerId: ownerId,
      visibility: 'private',
    );
  }

  void togglePlayPause() {
    if (_fileName == null) return;

    _isPlaying = !_isPlaying;
    if (_isPlaying) {
      _audioPlayer.resume();
    } else {
      _audioPlayer.pause();
    }
    notifyListeners();
  }

  void seek(double fraction) {
    if (_fileName == null || _duration == Duration.zero) return;

    final newPosition = Duration(
      milliseconds: (fraction * _duration.inMilliseconds).round(),
    );
    _position = newPosition;
    _audioPlayer.seek(newPosition);
    notifyListeners();
  }

  void updatePosition(Duration position) {
    _position = position;
    if (position >= _duration && _duration > Duration.zero) {
      _isPlaying = false;
    }
    notifyListeners();
  }

  void setVolume(double value) {
    _volume = value.clamp(0.0, 1.0);
    if (_isMuted && value > 0) {
      _isMuted = false;
    }
    _audioPlayer.setVolume(effectiveVolume);
    notifyListeners();
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    _audioPlayer.setVolume(effectiveVolume);
    notifyListeners();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
