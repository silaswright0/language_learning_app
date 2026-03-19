import 'package:flutter/material.dart';
import 'package:linguaflow/pages/create_deck_page.dart';

class DecksPage extends StatelessWidget {
  const DecksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your decks'),
        shape: Border.all(color: Colors.black),
      ),

      body: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          children: [
            Row(
              children: [
                _buildSummaryCard('New', '100'),
                const SizedBox(width: 12),
                _buildSummaryCard('Learning', '37'),
                const SizedBox(width: 12),
                _buildSummaryCard('Review', '133'),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: 2,
                itemBuilder: (context, index) {
                  const deckNames = ['English Vocab', 'Japanese 2000'];
                  const newCardCounts = ['15', '85'];
                  const learningCardCounts = ['25', '12'];
                  const reviewCardCounts = ['89', '44'];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: _cardDeck(
                      deckNames[index],
                      newCardCounts[index],
                      learningCardCounts[index],
                      reviewCardCounts[index],
                    ),
                  );
                },
              ),
            ),
            _createDeckButton(context),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.style), label: 'Decks'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Stats (Coming soon!)',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String label, String count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.black),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              count,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardDeck(
    String name,
    String newCards,
    String learningCards,
    String reviewCards,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: Colors.black),
      ),
      child: Row(
        children: [
          Container(width: 36, height: 36, alignment: Alignment.center),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildDeckStat(newCards),
                    const SizedBox(width: 24),
                    _buildDeckStat(learningCards),
                    const SizedBox(width: 24),
                    _buildDeckStat(reviewCards),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.edit, size: 24),
        ],
      ),
    );
  }

  Widget _buildDeckStat(String count) {
    return Text(
      count,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
    );
  }

  Widget _createDeckButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateDeckPage()),
          );
        },
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        child: const Text(
          'Create Deck',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
