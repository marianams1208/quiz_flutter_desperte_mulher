import 'package:flutter/material.dart';
import '../../Models/answer.dart';
import '../../Models/question.dart';

class QuestionWidget extends StatefulWidget {
  final Question question;
  final ValueChanged<Answer>? onChanged;
  final int? selectedScore;

  const QuestionWidget({
    super.key,
    required this.question,
    this.onChanged,
    this.selectedScore,
  });

  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  Answer? _selectedAnswer;

  @override
  void initState() {
    super.initState();
    _setInitialAnswer();
  }

  @override
  void didUpdateWidget(covariant QuestionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.question != widget.question ||
        oldWidget.selectedScore != widget.selectedScore) {
      _setInitialAnswer();
    }
  }

  void _setInitialAnswer() {
    if (widget.selectedScore == null) {
      _selectedAnswer = null;
      return;
    }

    for (final answer in widget.question.answers) {
      if (answer.score == widget.selectedScore) {
        _selectedAnswer = answer;
        return;
      }
    }
  }

  void _selectAnswer(Answer answer) {
    setState(() {
      _selectedAnswer = answer;
    });

    widget.onChanged?.call(answer);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionTitle(),
        const SizedBox(height: 14),
        _buildAnswersList(),
      ],
    );
  }

  Widget _buildQuestionTitle() {
    return Text(
      widget.question.title,
      style: const TextStyle(
        color: Color(0xFF4E2638),
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildAnswersList() {
    return Column(
      children: widget.question.answers.map((answer) {
        return _buildAnswerItem(answer);
      }).toList(),
    );
  }

  Widget _buildAnswerItem(Answer answer) {
    final bool isSelected = _selectedAnswer == answer;

    return GestureDetector(
      onTap: () => _selectAnswer(answer),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFE3ED) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFD85C8A)
                : const Color(0xFFF1D5DF),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: const Color(0xFFD85C8A).withOpacity(0.16),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
          ],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? const Color(0xFFD85C8A)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFD85C8A)
                      : const Color(0xFFB98A9E),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                answer.title,
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xFF7A2445)
                      : const Color(0xFF6D4B59),
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}