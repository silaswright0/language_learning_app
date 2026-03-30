import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/providers/flashdeck_provider.dart';
import 'package:linguaflow/pages/home_page.dart'; 
import 'package:linguaflow/pages/edit_deck.dart'; 
import 'package:linguaflow/pages/study_page.dart'; 

class FlashdecksPage extends StatelessWidget {
  const FlashdecksPage({super.key});

  // Placeholder navigation for Study
  void _studyDeck(BuildContext context, int deckId) {
    print("Navigating to Study Page for Deck: $deckId");
    Navigator.push(context, MaterialPageRoute(builder: (context) => StudyPage(deckId: deckId)));
  }

  // Placeholder navigation for Edit
  void _editDeck(BuildContext context, int deckId) {
    print("Navigating to Edit Page for Deck: $deckId");
    Navigator.push(context, MaterialPageRoute(builder: (context) => EditDeckPage(deckId: deckId)));
  }

  @override
  Widget build(BuildContext context) {
    final deckProvider = context.watch<FlashdeckProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
              (route) => false,
            );
          },
        ),
        title: const Text('Your Flashdecks', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      
      body: deckProvider.decks.isEmpty
          ? const Center(child: Text("No decks yet. Create one below!"))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 20, bottom: 100, left: 16, right: 16),
              itemCount: deckProvider.decks.length,
              itemBuilder: (context, index) {
                final deck = deckProvider.decks[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const Icon(Icons.style, color: Colors.indigo),
                    title: Text(deck.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${deck.cardCount} Cards'),
                    // Tapping the card triggers Study logic
                    onTap: () => _studyDeck(context, deck.id),
                    // Three dots menu
                    trailing: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (value) {
                        switch (value) {
                          case 'study':
                            _studyDeck(context, deck.id);
                            break;
                          case 'edit':
                            _editDeck(context, deck.id);
                            break;
                          case 'delete':
                            _showDeleteConfirm(context, deckProvider, deck.id);
                            break;
                        }
                      },
                      itemBuilder: (BuildContext context) => [
                        const PopupMenuItem(value: 'study', child: Text('Study')),
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                          value: 'delete', 
                          child: Text('Delete', style: TextStyle(color: Colors.red))
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton.icon(
            onPressed: () => _showAddDeckDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Create New Flashdeck', style: TextStyle(fontSize: 18)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, FlashdeckProvider provider, int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Deck?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await provider.deleteDeck(id);
              if (!context.mounted) {
                return;
              }
              Navigator.pop(context);
            }, 
            child: const Text("Delete", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );
  }

  void _showAddDeckDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Deck'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter deck name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await context.read<FlashdeckProvider>().addDeck(controller.text);
                if (!context.mounted) {
                  return;
                }
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
