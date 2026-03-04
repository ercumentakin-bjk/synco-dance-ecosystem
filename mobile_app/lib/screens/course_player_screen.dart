import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../models/course.dart';

class CoursePlayerScreen extends StatefulWidget {
  final Course course;
  final String? initialLessonId;

  const CoursePlayerScreen({Key? key, required this.course, this.initialLessonId}) : super(key: key);

  @override
  _CoursePlayerScreenState createState() => _CoursePlayerScreenState();
}

class _CoursePlayerScreenState extends State<CoursePlayerScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  
  Lesson? _currentLesson;
  Set<String> _completedLessons = {}; // Mocking enrollment progress initially
  bool _isLoadingVideo = false;

  @override
  void initState() {
    super.initState();
    _loadInitialLesson();
  }

  void _loadInitialLesson() {
    if (widget.course.sections.isEmpty) return;
    
    Lesson? lessonToLoad;
    if (widget.initialLessonId != null) {
      for (var s in widget.course.sections) {
        for (var l in s.lessons) {
          if (l.id == widget.initialLessonId) {
            lessonToLoad = l;
            break;
          }
        }
      }
    }
    
    lessonToLoad ??= widget.course.sections.first.lessons.first;
    _playLesson(lessonToLoad);
  }

  Future<void> _playLesson(Lesson lesson) async {
    setState(() {
      _currentLesson = lesson;
      _isLoadingVideo = true;
    });

    _disposeControllers(); // cleanup previous

    if (lesson.videoUrl != null && lesson.videoUrl!.isNotEmpty) {
      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(lesson.videoUrl!));
      
      try {
        await _videoPlayerController!.initialize();
        
        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController!,
          autoPlay: true,
          looping: false,
          allowFullScreen: true,
          errorBuilder: (context, errorMessage) {
            return Center(child: Text(errorMessage, style: const TextStyle(color: Colors.white)));
          },
        );
        
        // Listen for video completion to auto-progress
        _videoPlayerController!.addListener(() {
          if (_videoPlayerController!.value.position == _videoPlayerController!.value.duration) {
            _onLessonCompleted(lesson);
          }
        });
      } catch (e) {
        print("Error initializing video: $e");
      }
    }
    
    if (mounted) {
      setState(() {
        _isLoadingVideo = false;
      });
    }
  }

  void _onLessonCompleted(Lesson lesson) {
    setState(() {
      _completedLessons.add(lesson.id);
    });
    // In real app, call API to save progress:
    // await _apiClient.dio.post('/courses/${widget.course.id}/progress', data: {'lesson_id': lesson.id});
    
    // Autoplay next lesson logic...
  }

  void _disposeControllers() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.course.sections.isEmpty) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Bu kursta henüz içerik yok.')));
    }

    final totalLessons = widget.course.sections.expand((s) => s.lessons).length;
    final completedCount = _completedLessons.length;
    final progressVal = totalLessons > 0 ? completedCount / totalLessons : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentLesson?.title ?? 'Ders Oynatıcı'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          // Video Player Container
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black,
              child: _isLoadingVideo
                  ? const Center(child: CircularProgressIndicator())
                  : _chewieController != null && _chewieController!.videoPlayerController.value.isInitialized
                      ? Chewie(controller: _chewieController!)
                      : const Center(child: Text('Video yüklenemedi veya bulunamadı.', style: TextStyle(color: Colors.white))),
            ),
          ),
          
          // Progress Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Kurs İlerlemesi', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('$completedCount / $totalLessons tamamlandı'),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progressVal,
                  backgroundColor: Colors.grey[800],
                  color: const Color(0xFFBDBDBD),
                  minHeight: 8,
                ),
              ],
            ),
          ),
          const Divider(),
          
          // Curriculum List
          Expanded(
            child: ListView.builder(
              itemCount: widget.course.sections.length,
              itemBuilder: (context, index) {
                final section = widget.course.sections[index];
                return Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: true,
                    title: Text(section.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    children: section.lessons.map((lesson) {
                      final isPlaying = _currentLesson?.id == lesson.id;
                      final isCompleted = _completedLessons.contains(lesson.id);
                      
                      return ListTile(
                        tileColor: isPlaying ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : null,
                        leading: isCompleted 
                            ? const Icon(Icons.check_circle, color: const Color(0xFFBDBDBD))
                            : Icon(isPlaying ? Icons.play_arrow : Icons.play_circle_outline),
                        title: Text(
                          lesson.title,
                          style: TextStyle(fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal),
                        ),
                        trailing: lesson.durationSeconds != null
                                ? Text('${(lesson.durationSeconds! / 60).floor()}:${(lesson.durationSeconds! % 60).toString().padLeft(2, '0')}')
                                : null,
                        onTap: () => _playLesson(lesson),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
