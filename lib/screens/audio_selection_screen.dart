import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';
import 'youtube_selection_screen.dart';

class AudioSelectionScreen extends StatefulWidget {
  const AudioSelectionScreen({super.key});

  @override
  State<AudioSelectionScreen> createState() => _AudioSelectionScreenState();
}

class _AudioSelectionScreenState extends State<AudioSelectionScreen> {
  @override
  Widget build(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Audio'),
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade50,
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildAudioOption(
              context,
              title: 'No Audio',
              subtitle: 'Meditate in silence',
              icon: Icons.volume_off,
              onTap: () {
                audioProvider.stopAudio();
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
            _buildAudioOption(
              context,
              title: 'Generated Sounds',
              subtitle: 'Nature sounds, white noise, and more',
              icon: Icons.waves,
              onTap: () {
                _showGeneratedSoundsDialog(context);
              },
            ),
            const SizedBox(height: 16),
            _buildAudioOption(
              context,
              title: 'YouTube Meditation',
              subtitle: 'Browse and select from YouTube',
              icon: Icons.play_circle_outline,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const YouTubeSelectionScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildAudioOption(
              context,
              title: 'Local Audio Files',
              subtitle: 'Play your own meditation music',
              icon: Icons.music_note,
              onTap: () {
                _showLocalAudioDialog(context);
              },
            ),
            if (audioProvider.currentAudioType != null) ...[
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Currently Playing',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade900,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Type: ${audioProvider.currentAudioType}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (audioProvider.currentAudioSource != null)
                      Text(
                        'Source: ${audioProvider.currentAudioSource}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAudioOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.purple.shade700),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  void _showGeneratedSoundsDialog(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context, listen: false);
    final sounds = [
      {'name': 'Rain', 'type': 'rain'},
      {'name': 'Ocean Waves', 'type': 'ocean'},
      {'name': 'Forest', 'type': 'forest'},
      {'name': 'White Noise', 'type': 'white_noise'},
      {'name': 'Tibetan Singing Bowl', 'type': 'singing_bowl'},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Generated Sound'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: sounds.map((sound) {
            return ListTile(
              title: Text(sound['name']!),
              onTap: () {
                audioProvider.playGeneratedSound(sound['type']!);
                Navigator.pop(context);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Playing ${sound['name']}'),
                  ),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showLocalAudioDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Local Audio'),
        content: const Text(
          'To use local audio files, place them in the assets/sounds/ directory and reference them in your code.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

