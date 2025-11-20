import 'package:flutter/material.dart';
import 'package:teachercourse/services/user_service.dart';
import 'package:teachercourse/constants.dart';

class CreateQuizPage extends StatefulWidget {
  final int courseId;
  const CreateQuizPage({super.key, required this.courseId});

  @override
  State<CreateQuizPage> createState() => _CreateQuizPageState();
}

class _CreateQuizPageState extends State<CreateQuizPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();

  List<_QuestionItem> _questions = [];

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _addQuestion(); 
  }

  void _addQuestion() {
    setState(() {
      _questions.add(_QuestionItem.initial());
    });
  }

  void _removeQuestion(int i) {
    setState(() {
      _questions.removeAt(i);
    });
  }

  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) return;


    for (final q in _questions) {
      if (q.questionCtrl.text.trim().isEmpty) {
        _snack(' enter the full question ');
        return;
      }
      final validChoices = q.choices.where((c) => c.textCtrl.text.trim().isNotEmpty).toList();
      if (validChoices.length < 2) {
        _snack('each question must have at least two options');
        return;
      }
      if (q.correctIndex == null || q.correctIndex! < 0 || q.correctIndex! >= q.choices.length) {
        _snack('set the correct answer');
        return;
      }

      if (q.choices[q.correctIndex!].textCtrl.text.trim().isEmpty) {
        _snack('option is empty!');
        return;
      }
    }


    final List<Map<String, dynamic>> payloadQuestions = _questions.map((q) {
      return {
        'question_text': q.questionCtrl.text.trim(),
        'choices': List.generate(q.choices.length, (i) {
          return {
            'choice_text': q.choices[i].textCtrl.text.trim(),
            'is_correct' : q.correctIndex == i,
          };
        }),
      };
    }).toList();

    setState(() => _submitting = true);
    try {
      final res = await UserService.createQuiz(
        courseId: widget.courseId,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        questions: payloadQuestions,
      );

      if (!mounted) return;
      _snack(res['message']?.toString() ?? 'quiz created succesfully');
      Navigator.pop(context, true); 
    } catch (e) {
      if (!mounted) return;
      _snack(' failed to create: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text('Create Quizz', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: _dec('quiz title'),
              style: const TextStyle(color: Colors.white),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'enter quizz title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration: _dec('quiz description(optional)'),
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            const Text('questions', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),

            ...List.generate(_questions.length, (qi) {
              final q = _questions[qi];
              return Card(
                color: Colors.white.withOpacity(.06),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: q.questionCtrl,
                              decoration: _dec('question'),
                              style: const TextStyle(color: Colors.white),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'enter question' : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => _removeQuestion(qi),
                            icon: const Icon(Icons.delete, color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),


                      ...List.generate(q.choices.length, (ci) {
                        final c = q.choices[ci];
                        return Row(
                          children: [

                            Radio<int>(
                              activeColor: Colors.white,
                              value: ci,
                              groupValue: q.correctIndex,
                              onChanged: (v) {
                                setState(() => q.correctIndex = v);
                              },
                            ),
                            Expanded(
                              child: TextFormField(
                                
                                controller: c.textCtrl,
                                decoration: _dec('option ${ci + 1}'),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() => q.choices.removeAt(ci));
                              },
                              icon: const Icon(Icons.close, color: Colors.white54),
                            ),
                          ],
                        );
                      }),

                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() => q.choices.add(_ChoiceItem()));
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('add option'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addQuestion,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('add question'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
            ),

            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: _submitting
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kSecondaryColor,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _submit,
                      icon: const Icon(Icons.check),
                      label: const Text('create quiz'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(.08),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );
}


class _ChoiceItem {
  final TextEditingController textCtrl = TextEditingController();
}

class _QuestionItem {
  final TextEditingController questionCtrl = TextEditingController();
  List<_ChoiceItem> choices;
  int? correctIndex;

  _QuestionItem({required this.choices, this.correctIndex});

  factory _QuestionItem.initial() {
    return _QuestionItem(
      choices: [ _ChoiceItem(), _ChoiceItem() ],
      correctIndex: 0, 
    );
  }
}
