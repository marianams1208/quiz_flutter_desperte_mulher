import 'package:flutter/material.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({super.key});

  static const int maxScore = 60;

  @override
  Widget build(BuildContext context) {
    final int score = ModalRoute.of(context)!.settings.arguments as int;

    final double percentage = (score / maxScore).clamp(0, 1);
    final int percentageText = (percentage * 100).round();

    final ResultInfo result = _getResultInfo(percentageText);

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF4F7),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: const Color(0xFFFFF4F7),
          centerTitle: true,
          title: const Text(
            'Resultado',
            style: TextStyle(
              color: Color(0xFF7A2445),
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFFF4C9D9),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.07),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE3ED),
                              borderRadius: BorderRadius.circular(60),
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: Color(0xFFD85C8A),
                              size: 46,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Seu resultado final',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF7A2445),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '$score pontos',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFD85C8A),
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$percentageText% do questionário',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF8A5B6D),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 22),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: percentage,
                              minHeight: 12,
                              backgroundColor: const Color(0xFFFFE3ED),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFFD85C8A),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4F7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  result.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF7A2445),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  result.message,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF6D4B59),
                                    fontSize: 15,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/quiz',
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD85C8A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      'Refazer teste',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ResultInfo _getResultInfo(int percentage) {
    if (percentage <= 20) {
      return ResultInfo(
        title: 'Nível muito baixo',
        message:
            'Seu resultado indica poucos sinais dentro deste questionário. Continue cuidando de você e mantendo atenção aos seus sentimentos.',
      );
    }

    if (percentage <= 40) {
      return ResultInfo(
        title: 'Nível baixo',
        message:
            'Seu resultado mostra alguns pontos de atenção. Vale observar melhor sua rotina, suas emoções e como você tem se sentido.',
      );
    }

    if (percentage <= 60) {
      return ResultInfo(
        title: 'Nível moderado',
        message:
            'Seu resultado indica sinais importantes. Esse pode ser um bom momento para refletir com carinho sobre sua vida e suas escolhas.',
      );
    }

    if (percentage <= 80) {
      return ResultInfo(
        title: 'Nível alto',
        message:
            'Seu resultado aponta vários sinais de alerta. Procure acolhimento, converse com alguém de confiança e cuide da sua segurança emocional.',
      );
    }

    return ResultInfo(
      title: 'Nível extremo',
      message:
          'Seu resultado indica um nível muito elevado de alerta. Busque apoio, acolhimento e orientação. Você não precisa passar por isso sozinha.',
    );
  }
}

class ResultInfo {
  final String title;
  final String message;

  ResultInfo({
    required this.title,
    required this.message,
  });
}