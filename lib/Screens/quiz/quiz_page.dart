import 'package:flutter/material.dart';
import '../../Models/question.dart';
import '../../common/app_routes.dart';
import 'question_widget.dart';
import 'quiz_server.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final QuizServer _server = QuizServer();

  bool _isLoading = true;
  bool _isChangingPage = false;

  int _currentPage = 1;
  int _lastPage = 1;

  final List<Question> _questions = [];
  final Map<int, Map<int, int>> _scoresByPage = {};

  Map<int, int> get _currentPageScores {
    return _scoresByPage[_currentPage] ?? {};
  }

  bool get _allCurrentQuestionsAnswered {
    return _questions.isNotEmpty && _currentPageScores.length == _questions.length;
  }

  int get _totalScore {
    int total = 0;

    for (final pageScores in _scoresByPage.values) {
      for (final score in pageScores.values) {
        total += score;
      }
    }

    return total;
  }

  double get _progress {
    if (_lastPage == 0) return 0;
    return _currentPage / _lastPage;
  }

  bool get _isLastPage {
    return _currentPage == _lastPage;
  }

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  Future<void> _loadPage(int page) async {
    setState(() {
      _isLoading = true;
    });

    final result = await _server.fetchQuestions(page);

    if (!mounted) return;

    setState(() {
      _currentPage = result.page;
      _lastPage = result.lastPage;

      _questions
        ..clear()
        ..addAll(result.questions);

      _scoresByPage.putIfAbsent(_currentPage, () => {});
      _isLoading = false;
    });
  }

  Future<void> _nextPage() async {
    if (!_allCurrentQuestionsAnswered) return;

    if (_isLastPage) {
      _showResult();
      return;
    }

    setState(() {
      _isChangingPage = true;
    });

    final nextPage = _currentPage + 1;
    final result = await _server.fetchQuestions(nextPage);

    if (!mounted) return;

    setState(() {
      _currentPage = result.page;
      _lastPage = result.lastPage;

      _questions
        ..clear()
        ..addAll(result.questions);

      _scoresByPage.putIfAbsent(_currentPage, () => {});
      _isChangingPage = false;
    });
  }

  Future<void> _previousPage() async {
    if (_currentPage <= 1) return;

    setState(() {
      _isChangingPage = true;
    });

    final previousPage = _currentPage - 1;
    final result = await _server.fetchQuestions(previousPage);

    if (!mounted) return;

    setState(() {
      _currentPage = result.page;
      _lastPage = result.lastPage;

      _questions
        ..clear()
        ..addAll(result.questions);

      _scoresByPage.putIfAbsent(_currentPage, () => {});
      _isChangingPage = false;
    });
  }

  void _updateScore(int questionIndex, int score) {
    setState(() {
      _scoresByPage.putIfAbsent(_currentPage, () => {});
      _scoresByPage[_currentPage]![questionIndex] = score;
    });
  }

  void _showResult() {
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.resultPage,
      arguments: _totalScore,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFF4F7),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFD85C8A),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF4F7),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: const Color(0xFFFFF4F7),
        centerTitle: true,
        title: const Text(
          'Desperte Mulher',
          style: TextStyle(
            color: Color(0xFF7A2445),
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  return _buildQuestionCard(
                    index: index,
                    question: _questions[index],
                  );
                },
              ),
            ),
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD85C8A),
            Color(0xFFB13B6B),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD85C8A).withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Questionário de autoconhecimento',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Responda uma página por vez. Ao final, você verá seu resultado.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 9,
                    backgroundColor: Colors.white.withOpacity(0.35),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$_currentPage de $_lastPage',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard({
    required int index,
    required Question question,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFF4C9D9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: QuestionWidget(
  key: ValueKey('page_${_currentPage}_question_$index'),
  question: question,
  selectedScore: _currentPageScores[index],
  onChanged: (answer) {
    _updateScore(index, answer.score);
  },
),
    );
  }

  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          if (!_allCurrentQuestionsAnswered)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                'Responda todas as perguntas desta página para continuar.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF7A2445),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          Row(
            children: [
              if (_currentPage > 1)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isChangingPage ? null : _previousPage,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFB13B6B),
                      side: const BorderSide(
                        color: Color(0xFFB13B6B),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Voltar',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              if (_currentPage > 1) const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _allCurrentQuestionsAnswered && !_isChangingPage
                      ? _nextPage
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD85C8A),
                    disabledBackgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: _isChangingPage
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isLastPage ? 'Ver resultado' : 'Próxima página',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}