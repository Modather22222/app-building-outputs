import 'package:flutter/material.dart';

void main() {
  runApp(const FlashcardApp());
}

class Flashcard {
  const Flashcard({required this.question, required this.answer});

  final String question;
  final String answer;
}

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcards',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const FlashcardScreen(),
    );
  }
}

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  static const List<Flashcard> _cards = [
    Flashcard(
      question: 'What is Flutter?',
      answer:
          'A UI toolkit by Google for building natively compiled apps for '
          'mobile, web, and desktop from a single codebase.',
    ),
    Flashcard(
      question: 'What language does Flutter use?',
      answer: 'Dart — a client-optimized language with sound null safety.',
    ),
  ];

  int _index = 0;
  bool _showAnswer = false;

  void _flip() => setState(() => _showAnswer = !_showAnswer);

  void _goTo(int index) => setState(() {
        _index = index.clamp(0, _cards.length - 1);
        _showAnswer = false;
      });

  @override
  Widget build(BuildContext context) {
    final card = _cards[_index];
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards'), centerTitle: true),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: GestureDetector(
                  onTap: _flip,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Card(
                      key: ValueKey((_index, _showAnswer)),
                      elevation: 4,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _showAnswer ? Icons.lightbulb : Icons.help,
                              size: 40,
                              color: scheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _showAnswer ? card.answer : card.question,
                              key: ValueKey(
                                  '${_index}-${_showAnswer ? 'a' : 'q'}'),
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(height: 1.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _showAnswer ? 'Tap to see question' : 'Tap to flip',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed:
                        _index > 0 ? () => _goTo(_index - 1) : null,
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'Previous card',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('${_index + 1} / ${_cards.length}'),
                  ),
                  IconButton.filledTonal(
                    onPressed: _index < _cards.length - 1
                        ? () => _goTo(_index + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'Next card',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
