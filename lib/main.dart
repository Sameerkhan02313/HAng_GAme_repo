import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const HangmanApp());
}

class HangmanApp extends StatelessWidget {
  const HangmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hangman',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const GamePage(),
    );
  }
}
class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  static const int maxWrong = 6;

  final List<String> _words = [
    'FLUTTER', 'WIDGET', 'DART', 'ANDROID', 'KEYBOARD',
    'PROJECT', 'MOBILE', 'COMPILER', 'BUTTON', 'SCREEN',
    'MOUSE', 'HARDWARE', 'LAPTOP',
  ];

  late String _word = _words[Random().nextInt(_words.length)];
  final Set<String> _guessed = {};

  int get _wrongCount =>
      _guessed.where((letter) => !_word.contains(letter)).length;

  bool get _won => _word.split('').every(_guessed.contains);

  bool get _lost => _wrongCount >= maxWrong;

  bool get _gameOver => _won || _lost;

  String get _displayWord {
    return _word
        .split('')
        .map((letter) => (_guessed.contains(letter) || _lost) ? letter : '_')
        .join(' ');
  }

  void _guess(String letter) {
    if (_gameOver || _guessed.contains(letter)) return;
    setState(() {
      _guessed.add(letter);
    });
  }

  void _newGame() {
    setState(() {
      _word = _words[Random().nextInt(_words.length)];
      _guessed.clear();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hangman'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh),
            onPressed: _newGame,

          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Wrong guesses: $_wrongCount / $maxWrong',
              style: const TextStyle(fontSize: 18),
            ),
            Expanded(
              child: Center(
                child: CustomPaint(
                  size: const Size(200, 220),
                  painter: HangmanPainter(_wrongCount),
                ),
              ),
            ),
            Text(
              _displayWord,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 12),
            if (_won)
              const Text(
                'You won! 🎉',
                style: TextStyle(fontSize: 22, color: Colors.green),
              ),
            if (_lost)
              const Text(
                'You lost! 💀',
                style: TextStyle(fontSize: 22, color: Colors.red),
              ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('').map((letter) {
                final used = _guessed.contains(letter);
                final correct = _word.contains(letter);
                return SizedBox(
                  width: 40,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      disabledBackgroundColor: used
                          ? (correct ? Colors.green : Colors.red)
                          : null,
                      disabledForegroundColor: used ? Colors.white : null,
                    ),
                    onPressed:
                    (used || _gameOver) ? null : () => _guess(letter),
                    child: Text(letter),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            if (_gameOver)
              FilledButton(
                onPressed: _newGame,
                child: const Text('Play again'),
              ),
          ],
        ),
      ),
    );
  }
}

class HangmanPainter extends CustomPainter {
  HangmanPainter(this.wrong);

  final int wrong;

  @override
  void paint(Canvas canvas, Size size) {
    final gallows = Paint()
      ..color = Colors.brown
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final person = Paint()
      ..color = Colors.indigo
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Gallows: base, pole, top bar, rope
    canvas.drawLine(const Offset(20, 210), const Offset(180, 210), gallows);
    canvas.drawLine(const Offset(60, 210), const Offset(60, 20), gallows);
    canvas.drawLine(const Offset(60, 20), const Offset(140, 20), gallows);
    canvas.drawLine(const Offset(140, 20), const Offset(140, 50), gallows);

    // One body part per wrong guess
    if (wrong >= 1) canvas.drawCircle(const Offset(140, 70), 20, person);
    if (wrong >= 2) {
      canvas.drawLine(const Offset(140, 90), const Offset(140, 150), person);
    }
    if (wrong >= 3) {
      canvas.drawLine(const Offset(140, 105), const Offset(110, 130), person);
    }
    if (wrong >= 4) {
      canvas.drawLine(const Offset(140, 105), const Offset(170, 130), person);
    }
    if (wrong >= 5) {
      canvas.drawLine(const Offset(140, 150), const Offset(115, 190), person);
    }
    if (wrong >= 6) {
      canvas.drawLine(const Offset(140, 150), const Offset(165, 190), person);
    }
  }

  @override
  bool shouldRepaint(HangmanPainter oldDelegate) => oldDelegate.wrong != wrong;
}