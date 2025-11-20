// course_details_page.dart
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/create_quizz_page.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/quiz_details_page.dart';
import 'package:teachercourse/constants.dart';
import 'package:teachercourse/services/user_service.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseDetailsPage extends StatefulWidget {
  final int courseId;
  const CourseDetailsPage({super.key, required this.courseId});

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  late Future<Map<String, dynamic>> _future;
  late Future<List<Map<String, dynamic>>> _quizzesFuture;

  bool _uploadingVideo = false;
  bool _uploadingMaterial = false;

  static const String _base = 'http://10.0.2.2:8000';

  @override
  void initState() {
    super.initState();
    _future = UserService.getCourseDetailsRaw(widget.courseId);
    _quizzesFuture = UserService.getCourseQuizzes(widget.courseId);
  }

  Future<void> _reload() async {
    final nextCourse = UserService.getCourseDetailsRaw(widget.courseId);
    final nextQuizzes = UserService.getCourseQuizzes(widget.courseId);
    setState(() {
      _future = nextCourse;
      _quizzesFuture = nextQuizzes;
    });
    await Future.wait([nextCourse, nextQuizzes]);
  }

  /// يرجّع كائن الكورس بغضّ النظر عن تغليف الاستجابة
  Map<String, dynamic> _extractCourse(Map<String, dynamic> raw) {
    final data = raw['data'];
    if (data is Map && data['course'] is Map) return Map<String, dynamic>.from(data['course']);
    if (raw['course'] is Map) return Map<String, dynamic>.from(raw['course']);
    if (raw.containsKey('title')) return raw; // الكورس نفسه
    return raw; // لا نرمي خطأ؛ نخليها أكثر سماحية
  }

  /// يصلّح localhost/127.0.0.1 + يبني رابط مطلق إذا كان نسبي
  String _fixLocalUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    var fixed = url.replaceAll('\\', '/').trim();

    if (!fixed.startsWith('http://') && !fixed.startsWith('https://')) {
      if (!fixed.startsWith('/')) fixed = '/$fixed';
      fixed = '$_base$fixed';
    }

    try {
      final u = Uri.parse(fixed);
      if (u.host == '127.0.0.1' || u.host == 'localhost') {
        return u.replace(host: '10.0.2.2').toString();
      }
      return fixed;
    } catch (_) {
      return fixed
          .replaceAll('127.0.0.1', '10.0.2.2')
          .replaceAll('localhost', '10.0.2.2');
    }
  }

  String _fmtPrice(dynamic p) {
    final s = p?.toString() ?? '';
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  /// يفتح الفيديو/الملف في تطبيق خارجي (أبسط حل حالياً)
  Future<void> _openExternal(String rawUrl) async {
    try {
      var fixed = _fixLocalUrl(rawUrl);
      if (fixed.isEmpty) throw 'empty';
      fixed = fixed.replaceAll(' ', '%20');
      if (!fixed.startsWith('http://') && !fixed.startsWith('https://')) {
        fixed = 'http://$fixed';
      }
      final uri = Uri.parse(fixed);

      bool opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      if (!opened) opened = await launchUrl(uri, mode: LaunchMode.inAppWebView);
      if (!opened) throw 'failed';
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(' failed: $e')),
      );
    }
  }

  /// يلتقط قيمة رابط الفيديو حتى لو اختلف اسم المفتاح في الرِسبونس
  String _extractVideoUrl(dynamic v) {
    if (v is Map) {
      for (final k in ['video_path', 'url', 'path', 'src', 'file', 'file_path']) {
        final val = v[k];
        if (val != null && val.toString().trim().isNotEmpty) {
          return val.toString();
        }
      }
      return v.values.isNotEmpty ? v.values.first.toString() : '';
    }
    return v?.toString() ?? '';
  }

  Future<void> _pickAndUploadVideos() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['mp4', 'mov', 'mkv', 'avi'],
      );
      if (res == null || res.paths.isEmpty) return;

      final paths = res.paths.whereType<String>().toList();
      setState(() => _uploadingVideo = true);

      final out = await UserService.addToCourse(
        courseId: widget.courseId,
        videoPaths: paths,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(out['message']?.toString() ?? 'video added')),
      );
      await _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('failed:$e')),
      );
    } finally {
      if (mounted) setState(() => _uploadingVideo = false);
    }
  }

  Future<void> _pickAndUploadMaterials() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx'],
      );
      if (res == null || res.paths.isEmpty) return;

      final paths = res.paths.whereType<String>().toList();
      setState(() => _uploadingMaterial = true);

      final out = await UserService.addToCourse(
        courseId: widget.courseId,
        materialPaths: paths,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(out['message']?.toString() ?? 'file added')),
      );
      await _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(' failed $e')),
      );
    } finally {
      if (mounted) setState(() => _uploadingMaterial = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Course Details', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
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
                    Text(' failed to get: ${snap.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: _reload, child: const Text('retry')),
                  ],
                ),
              ),
            );
          }

          final course = _extractCourse(snap.data!);
          final title = (course['title'] ?? '').toString();
          final description = (course['description'] ?? '').toString();
          final price = _fmtPrice(course['price']);
          final thumb = _fixLocalUrl(course['thumbnail_path']?.toString());
          final List videos = (course['videos'] as List?) ?? const [];
          final List materials = (course['materials'] as List?) ?? const [];

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (thumb.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      thumb,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 180,
                        color: Colors.white12,
                        alignment: Alignment.center,
                        child: const Text('failed to load image',
                            style: TextStyle(color: Colors.white70)),
                      ),
                    ),
                  ),
                if (thumb.isNotEmpty) const SizedBox(height: 12),

                Text(title,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('price: $price', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                Text(description, style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 16),

                const Divider(color: Colors.white24),
                const SizedBox(height: 8),
                const Text('videos',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),

                if (videos.isEmpty)
                  const Text('no videos yet', style: TextStyle(color: Colors.white70))
                else
                  ...List.generate(videos.length, (i) {
                    final v = videos[i];
                    final rawUrl = _extractVideoUrl(v);
                    final url = _fixLocalUrl(rawUrl);
                    final fileName = Uri.tryParse(url)?.pathSegments.last ?? 'Video ${i + 1}';

                    return Card(
                      color: Colors.white.withOpacity(0.08),
                      child: ListTile(
                        title: Text(fileName, style: const TextStyle(color: Colors.white)),
                        subtitle: Text(url,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white60)),
                        trailing: const Icon(Icons.play_circle_fill, color: Colors.white),
                        onTap: () => _openExternal(rawUrl),
                      ),
                    );
                  }),

                const SizedBox(height: 12),

                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: _uploadingVideo ? null : _pickAndUploadVideos,
                        icon: _uploadingVideo
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.upload),
                        label: const Text('add video'),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                      ),
                    ),
                    SizedBox(
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: _uploadingMaterial ? null : _pickAndUploadMaterials,
                        icon: _uploadingMaterial
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.attach_file),
                        label: const Text('add file'),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                      ),
                    ),
                    SizedBox(
                      height: 44,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CreateQuizPage(courseId: widget.courseId)),
                          );
                          if (ok == true && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('quiz  created')),
                            );
                            await _reload();
                          }
                        },
                        icon: const Icon(Icons.quiz_outlined),
                        label: const Text('add quiz'),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                const Divider(color: Colors.white24),
                const SizedBox(height: 8),
                const Text('files',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),

                if (materials.isEmpty)
                  const Text('no files yet', style: TextStyle(color: Colors.white70))
                else
                  ...materials.map((m) {
                    final path = (m is Map && m['file_path'] != null) ? m['file_path'].toString() : m.toString();
                    final fixed = _fixLocalUrl(path);
                    final name = Uri.tryParse(fixed)?.pathSegments.last ?? 'Material';
                    return Card(
                      color: Colors.white.withOpacity(0.08),
                      child: ListTile(
                        title: Text(name, style: const TextStyle(color: Colors.white)),
                        subtitle: Text(fixed,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60)),
                        trailing: const Icon(Icons.open_in_new, color: Colors.white),
                        onTap: () => _openExternal(path),
                      ),
                    );
                  }).toList(),

                const SizedBox(height: 16),
                const Divider(color: Colors.white24),
                const SizedBox(height: 8),
                const Text('quizzes',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),

                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _quizzesFuture,
                  builder: (context, qsnap) {
                    if (qsnap.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (qsnap.hasError) {
                      return Text(' failed to get quizzes: ${qsnap.error}',
                          style: const TextStyle(color: Colors.white70));
                    }
                    final quizzes = qsnap.data ?? [];
                    if (quizzes.isEmpty) {
                      return const Text('no quizzes yet', style: TextStyle(color: Colors.white70));
                    }

                    return Column(
                      children: List.generate(quizzes.length, (i) {
                        final q = quizzes[i];
                        final qId = int.tryParse(q['id'].toString());
                        final qTitle = (q['title'] ?? 'quizz').toString();
                        final qCount = q['questions_count'];

                        return Card(
                          color: Colors.white.withOpacity(.08),
                          child: ListTile(
                            title: Text(qTitle, style: const TextStyle(color: Colors.white)),
                            subtitle: qCount != null
                                ? Text('number of question: $qCount', style: const TextStyle(color: Colors.white70))
                                : null,
                            trailing: const Icon(Icons.chevron_right, color: Colors.white),
                            onTap: qId == null
                                ? null
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => QuizDetailsPage(quizId: qId, quizTitle: qTitle),
                                      ),
                                    );
                                  },
                          ),
                        );
                      }),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
