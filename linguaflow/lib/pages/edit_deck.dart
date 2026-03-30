import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/providers/flashdeck_provider.dart';
import 'package:linguaflow/pages/study_page.dart';

class EditDeckPage extends StatelessWidget {
  final int deckId;
  const EditDeckPage({super.key, required this.deckId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FlashdeckProvider>();
    final deck = provider.decks.firstWhere((d) => d.id == deckId);

    return Scaffold(
      appBar: AppBar(
        title: Text("Edit ${deck.title}"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 80),
        itemCount: deck.cards.length,
        itemBuilder: (context, index) {
          final card = deck.cards[index];
          return Card(
            child: ListTile(
              title: Text(card.front, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(card.back),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => provider.removeCard(deckId, card.id),
              ),
            ),
          );
        },
      ),
      
      // --- DUAL FLOATING ACTION BUTTONS ---
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // STUDY BUTTON (Bottom Left)
            FloatingActionButton.extended(
              heroTag: "studyBtn", // Unique tag required
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => StudyPage(deckId: deckId)),
                );
              },
              label: const Text("Study"),
              icon: const Icon(Icons.menu_book),
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),

            // ADD CARD BUTTON (Bottom Right)
            FloatingActionButton.extended(
              heroTag: "addBtn", // Unique tag required
              onPressed: () => _showAddCardDialog(context, deckId),
              label: const Text("Add Card"),
              icon: const Icon(Icons.add),
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCardDialog(BuildContext context, int deckId) {
    final frontController = TextEditingController();
    final backController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("New Card"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: frontController, decoration: const InputDecoration(hintText: "Front (e.g. Hola)")),
            TextField(controller: backController, decoration: const InputDecoration(hintText: "Back (e.g. Hello)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              await context.read<FlashdeckProvider>().addCard(deckId, frontController.text, backController.text);
              if (!context.mounted) {
                return;
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          )
        ],
      ),
    );
  }
}
