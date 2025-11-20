import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/course_details_view.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/widgets/glass_courses_card.dart';
import 'package:teachercourse/services/user_service.dart';

class MyCoursesListView extends StatefulWidget {
  const MyCoursesListView({Key? key}) : super(key: key);

  @override
  State<MyCoursesListView> createState() => _MyCoursesListViewState();
}

class _MyCoursesListViewState extends State<MyCoursesListView> {
  late Future<List<Map<String, dynamic>>> _future;

  int? _deletingId; 

  @override
  void initState() {
    super.initState();
    _future = UserService.getMyCourses();
  }

  Future<void> _reload() async {
    setState(() {
      _future = UserService.getMyCourses();
    });
    await _future;
  }

  String _formatPrice(dynamic p) {
    final s = '$p';
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  String _normalizeUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    var u = url;
    if (u.startsWith('http://127.0.0.1')) {
      u = u.replaceFirst('http://127.0.0.1', 'http://10.0.2.2');
    } else if (u.startsWith('http://localhost')) {
      u = u.replaceFirst('http://localhost', 'http://10.0.2.2');
    }
    return u;
  }

  int? _parseId(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }

  Future<void> _confirmAndDelete(int courseId) async {
    
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Course'),
        content: const Text('are you sure that you want to delete this course?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('delete')),
        ],
      ),
    );

    if (ok != true) return;

    try {
      setState(() => _deletingId = courseId);

      final res = await UserService.deleteCourse(courseId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message']?.toString() ?? 'course deleted')),
      );
      await _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('failed to delete: $e')),
      );
    } finally {
      if (mounted) setState(() => _deletingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Error: ${snap.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _reload,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final courses = snap.data ?? [];
        if (courses.isEmpty) {
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              children: const [
                SizedBox(height: 200),
                Center(
                  child: Text(
                    'No courses yet, upload now!',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final c = courses[index];
              final String thumb = _normalizeUrl(c['thumbnail_path'] as String?);
              final int? id = _parseId(c['id']);

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: GestureDetector(
                  onTap: () {
                    if (id == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invalid course id')),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseDetailsView(courseId: id),
                      ),
                    );
                  },
                  child: GlassCoursesCard(
                    title: c['title']?.toString() ?? 'No Title',
                    value: '${_formatPrice(c['price'])} ',
                    icon: Icons.euro,
                    thumbnailUrl: thumb,

                    onDelete: (id == null || _deletingId == id)
                        ? null 
                        : () => _confirmAndDelete(id),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
