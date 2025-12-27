import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';

class YouTubeSelectionScreen extends StatefulWidget {
  const YouTubeSelectionScreen({super.key});

  @override
  State<YouTubeSelectionScreen> createState() => _YouTubeSelectionScreenState();
}

class _YouTubeSelectionScreenState extends State<YouTubeSelectionScreen> {
  final TextEditingController _urlController = TextEditingController();
  final List<Map<String, String>> _popularMeditations = [
    {
      'title': '10 Minute Meditation',
      'videoId': 'u9Q8D6n-3qw',
      'thumbnail': 'https://img.youtube.com/vi/u9Q8D6n-3qw/mqdefault.jpg',
    },
    {
      'title': 'Guided Mindfulness',
      'videoId': 'ZToicYcHIOU',
      'thumbnail': 'https://img.youtube.com/vi/ZToicYcHIOU/mqdefault.jpg',
    },
    {
      'title': 'Body Scan Meditation',
      'videoId': 'ihwcw_ofuME',
      'thumbnail': 'https://img.youtube.com/vi/ihwcw_ofuME/mqdefault.jpg',
    },
    {
      'title': 'Breathing Exercise',
      'videoId': 'tybOi4hjZFQ',
      'thumbnail': 'https://img.youtube.com/vi/tybOi4hjZFQ/mqdefault.jpg',
    },
  ];

  String? _extractVideoId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    
    if (uri.host.contains('youtube.com')) {
      return uri.queryParameters['v'];
    } else if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.last : null;
    }
    return null;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('YouTube Meditation'),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter YouTube URL',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade900,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _urlController,
                decoration: InputDecoration(
                  hintText: 'https://www.youtube.com/watch?v=...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      final videoId = _extractVideoId(_urlController.text);
                      if (videoId != null) {
                        audioProvider.playYouTubeAudio(videoId);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('YouTube audio selected'),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Invalid YouTube URL'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Popular Meditations',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade900,
                    ),
              ),
              const SizedBox(height: 16),
              ..._popularMeditations.map((meditation) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        meditation['thumbnail']!,
                        width: 80,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 80,
                            height: 60,
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.play_circle_outline),
                          );
                        },
                      ),
                    ),
                    title: Text(meditation['title']!),
                    trailing: const Icon(Icons.play_circle_outline),
                    onTap: () {
                      audioProvider.playYouTubeAudio(meditation['videoId']!);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Playing ${meditation['title']}'),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}

