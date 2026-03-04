import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/course.dart';

class CourseDetailScreen extends StatelessWidget {
  final Course course;

  const CourseDetailScreen({Key? key, required this.course}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(course.title, style: const TextStyle(shadows: [Shadow(color: Colors.black, blurRadius: 4)])),
              background: course.thumbnailUrl != null
                  ? CachedNetworkImage(
                      imageUrl: course.thumbnailUrl!,
                      fit: BoxFit.cover,
                      color: Colors.black.withOpacity(0.4),
                      colorBlendMode: BlendMode.darken,
                    )
                  : Container(color: Colors.grey[800]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Kurs Hakkında', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(
                        '\$${course.price.toStringAsFixed(2)}',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    course.description,
                    style: TextStyle(fontSize: 16, color: Colors.grey[300], height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  const Text('Müfredat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final section = course.sections[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                      ),
                      const SizedBox(height: 8),
                      ...section.lessons.map((lesson) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              lesson.isPreview ? Icons.play_circle_outline : Icons.lock_outline,
                              color: lesson.isPreview ? const Color(0xFFBDBDBD) : Colors.grey,
                            ),
                            title: Text(lesson.title),
                            trailing: lesson.durationSeconds != null
                                ? Text('${(lesson.durationSeconds! / 60).floor()}:${(lesson.durationSeconds! % 60).toString().padLeft(2, '0')}')
                                : null,
                            onTap: lesson.isPreview
                                ? () {
                                    // Play preview
                                    // context.push('/course/${course.id}/player', extra: {'course': course, 'initial_lesson': lesson});
                                  }
                                : null, // Locked
                          )),
                      const Divider(),
                    ],
                  ),
                );
              },
              childCount: course.sections.length,
            ),
          ),
          SliverToBoxAdapter(child: const SizedBox(height: 100)), // Bottom padding
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              // Go to checkout
              // Because it's a course, we might treat it similarly to product checkout
              // context.push('/checkout/${course.id}', extra: {"type": "course", "item": course});
            },
            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text('Kursa Katıl — \$${course.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
  }
}
