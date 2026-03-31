import 'package:flutter/material.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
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

  void rateCard(
    BuildContext context,
    int cardId,
    fsrs.Rating rating,
    int dueCardCount,
    int cardIndex,
  ) {
    context.read<FlashdeckProvider>().reviewCard(widget.deckId, cardId, rating);

    setState(() {
      showFront = true;

      if (cardIndex >= dueCardCount - 1) {
        currentIndex = 0;
      } else {
        currentIndex = cardIndex;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlashdeckProvider>();
    final deck = provider.decks.firstWhere((d) => d.id == widget.deckId);
    final dueCards = provider.getDueCards(widget.deckId);

    if (deck.cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text("No cards to study!")),
      );
    }

    if (dueCards.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Studying: ${deck.title}"),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: Text("No cards are due right now!")),
      );
    }

    int cardIndex = currentIndex;
    if (cardIndex >= dueCards.length) {
      cardIndex = dueCards.length - 1;
    }

    final currentCard = dueCards[cardIndex];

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
            Text(
              "Card ${cardIndex + 1} of ${dueCards.length}",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            FlashcardWidget(
              text: showFront ? currentCard.front : currentCard.back,
              isFront: showFront,
              onTap: () => setState(() => showFront = !showFront),
            ),
            const SizedBox(height: 40),
            Text(
              showFront
                  ? "Tap the card to see the answer."
                  : "How well did you remember it?",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            if (!showFront)
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => rateCard(
                      context,
                      currentCard.id,
                      fsrs.Rating.again,
                      dueCards.length,
                      cardIndex,
                    ),
                    child: const Text("Again"),
                  ),
                  ElevatedButton(
                    onPressed: () => rateCard(
                      context,
                      currentCard.id,
                      fsrs.Rating.hard,
                      dueCards.length,
                      cardIndex,
                    ),
                    child: const Text("Hard"),
                  ),
                  ElevatedButton(
                    onPressed: () => rateCard(
                      context,
                      currentCard.id,
                      fsrs.Rating.good,
                      dueCards.length,
                      cardIndex,
                    ),
                    child: const Text("Good"),
                  ),
                  ElevatedButton(
                    onPressed: () => rateCard(
                      context,
                      currentCard.id,
                      fsrs.Rating.easy,
                      dueCards.length,
                      cardIndex,
                    ),
                    child: const Text("Easy"),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
