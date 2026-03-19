import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/providers/flashdeck_provider.dart';
import 'package:linguaflow/components/card.dart';

class StudyPage extends StatefulWidget {
  final int deckId;
  const StudyPage({super.key, required this.deckId});

  @override
  State<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends State<StudyPage> {
  int currentIndex = 0;
  bool showFront = true;

  @override
  Widget build(BuildContext context) {
    final deck = context.watch<FlashdeckProvider>().decks.firstWhere((d) => d.id == widget.deckId);
    final cards = deck.cards;

    if (cards.isEmpty) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text("No cards to study!")));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Studying: ${deck.title}"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Card ${currentIndex + 1} of ${cards.length}", style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            FlashcardWidget(
              text: showFront ? cards[currentIndex].front : cards[currentIndex].back,
              isFront: showFront,
              onTap: () => setState(() => showFront = !showFront),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: currentIndex > 0 ? () => setState(() { currentIndex--; showFront = true; }) : null,
                  child: const Text("Previous"),
                ),
                ElevatedButton(
                  onPressed: currentIndex < cards.length - 1 ? () => setState(() { currentIndex++; showFront = true; }) : null,
                  child: const Text("Next"),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}