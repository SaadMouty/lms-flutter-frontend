import 'package:flutter/material.dart';
import 'package:teachercourse/constants.dart';
import 'package:teachercourse/services/user_service.dart';

class QuizDetailsPage extends StatefulWidget {
  final int quizId;
  final String? quizTitle;
  const QuizDetailsPage({super.key, required this.quizId, this.quizTitle});

  @override
  State<QuizDetailsPage> createState() => _QuizDetailsPageState();
}

class _QuizDetailsPageState extends State<QuizDetailsPage> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = UserService.getQuizDetails(widget.quizId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: Text(widget.quizTitle ?? ' quiz details',
            style: const TextStyle(color: Colors.white)),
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
              child: Text(' failed: ${snap.error}',
                  style: const TextStyle(color: Colors.white)),
            );
          }

          final quiz = snap.data!;
          final title = (quiz['title'] ?? '').toString();
          final desc  = (quiz['description'] ?? '').toString();
          final List questions = (quiz['questions'] as List?) ?? const [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (title.isNotEmpty)
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
              if (desc.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(desc, style: const TextStyle(color: Colors.white70)),
              ],
              const SizedBox(height: 16),

              if (questions.isEmpty)
                const Text('no questions yet',
                    style: TextStyle(color: Colors.white70))
              else
                ...List.generate(questions.length, (qi) {
                  final q = questions[qi] as Map;
                  final qText = (q['question_text'] ?? '').toString();
                  final List choices = (q['choices'] as List?) ?? const [];

                  return Card(
                    color: Colors.white.withOpacity(.08),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Q${qi + 1}: $qText',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          ...choices.map((c) {
                            final cm = c as Map;
                            final text = (cm['choice_text'] ?? '').toString();
                            final isCorrect = (cm['is_correct'] == true ||
                                cm['is_correct'] == 1);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: BoxDecoration(
                                color: isCorrect
                                    ? Colors.green.withOpacity(.18)
                                    : Colors.white.withOpacity(.06),
                                borderRadius: BorderRadius.circular(8),
                                border: isCorrect
                                    ? Border.all(
                                        color:
                                            Colors.greenAccent.withOpacity(.6))
                                    : null,
                              ),
                              child: ListTile(
                                dense: true,
                                title: Text(text,
                                    style:
                                        const TextStyle(color: Colors.white)),
                                trailing: isCorrect
                                    ? const Icon(Icons.check_circle,
                                        color: Colors.greenAccent)
                                    : null,
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
