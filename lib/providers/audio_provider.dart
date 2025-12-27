import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioProvider with ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  String? _currentAudioType; // 'local', 'generated', 'youtube', 'none'
  String? _currentAudioSource;
  double _volume = 0.5;

  bool get isPlaying => _isPlaying;
  String? get currentAudioType => _currentAudioType;
  String? get currentAudioSource => _currentAudioSource;
  double get volume => _volume;

  AudioProvider() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      _isPlaying = state == PlayerState.playing;
      notifyListeners();
    });
  }

  Future<void> playLocalAudio(String assetPath) async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(assetPath));
      _currentAudioType = 'local';
      _currentAudioSource = assetPath;
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error playing local audio: $e');
    }
  }

  Future<void> playGeneratedSound(String soundType) async {
    // For generated sounds, we'll use a simple approach
    // In a production app, you might use a sound synthesis library
    _currentAudioType = 'generated';
    _currentAudioSource = soundType;
    _isPlaying = true;
    notifyListeners();
  }

  Future<void> playYouTubeAudio(String videoId) async {
    // YouTube integration would require youtube_player_flutter
    // For now, we'll just track the selection
    _currentAudioType = 'youtube';
    _currentAudioSource = videoId;
    _isPlaying = true;
    notifyListeners();
  }

  Future<void> pauseAudio() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> resumeAudio() async {
    await _audioPlayer.resume();
    _isPlaying = true;
    notifyListeners();
  }

  Future<void> stopAudio() async {
    await _audioPlayer.stop();
    _isPlaying = false;
    _currentAudioType = null;
    _currentAudioSource = null;
    notifyListeners();
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
    _audioPlayer.setVolume(_volume);
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}

