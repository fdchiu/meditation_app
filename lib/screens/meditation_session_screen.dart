import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meditation_provider.dart';
import '../providers/audio_provider.dart';
import 'feedback_screen.dart';

class MeditationSessionScreen extends StatefulWidget {
  const MeditationSessionScreen({super.key});

  @override
  State<MeditationSessionScreen> createState() => _MeditationSessionScreenState();
}

class _MeditationSessionScreenState extends State<MeditationSessionScreen> {
  Timer? _timer;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    final meditationProvider = Provider.of<MeditationProvider>(context, listen: false);
    meditationProvider.startMeditation();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final meditationProvider = Provider.of<MeditationProvider>(context, listen: false);
      final currentDuration = meditationProvider.currentDuration;
      final selectedDuration = meditationProvider.selectedDuration;

      if (currentDuration >= selectedDuration * 60) {
        _completeSession();
      } else if (!_isPaused) {
        meditationProvider.updateDuration(currentDuration + 1);
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
    final audioProvider = Provider.of<AudioProvider>(context, listen: false);
    if (_isPaused) {
      audioProvider.pauseAudio();
    } else {
      audioProvider.resumeAudio();
    }
  }

  void _completeSession() {
    _timer?.cancel();
    final audioProvider = Provider.of<AudioProvider>(context, listen: false);
    audioProvider.stopAudio();
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => FeedbackScreen(
          duration: Provider.of<MeditationProvider>(context, listen: false)
              .currentDuration,
          audioType: audioProvider.currentAudioType,
          audioSource: audioProvider.currentAudioSource,
        ),
      ),
    );
  }

  void _cancelSession() {
    _timer?.cancel();
    final meditationProvider = Provider.of<MeditationProvider>(context, listen: false);
    final audioProvider = Provider.of<AudioProvider>(context, listen: false);
    
    audioProvider.stopAudio();
    meditationProvider.cancelMeditation();
    
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final meditationProvider = Provider.of<MeditationProvider>(context);
    final audioProvider = Provider.of<AudioProvider>(context);
    final currentDuration = meditationProvider.currentDuration;
    final selectedDuration = meditationProvider.selectedDuration;
    final totalSeconds = selectedDuration * 60;
    final progress = currentDuration / totalSeconds;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade800,
              Colors.purple.shade600,
              Colors.blue.shade700,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: _cancelSession,
                    ),
                    Text(
                      'Meditation',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 280,
                          height: 280,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            backgroundColor: Colors.white.withOpacity(0.3),
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              _formatTime(currentDuration),
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '/ ${_formatTime(totalSeconds)}',
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 60),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          iconSize: 64,
                          icon: Icon(
                            _isPaused ? Icons.play_circle_filled : Icons.pause_circle_filled,
                            color: Colors.white,
                            size: 64,
                          ),
                          onPressed: _togglePause,
                        ),
                        const SizedBox(width: 32),
                        IconButton(
                          iconSize: 64,
                          icon: const Icon(
                            Icons.stop_circle,
                            color: Colors.white,
                            size: 64,
                          ),
                          onPressed: _completeSession,
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    if (audioProvider.currentAudioType != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.music_note, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Audio: ${audioProvider.currentAudioType}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Breathe deeply and focus on the present moment',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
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

