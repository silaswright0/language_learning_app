import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for HapticFeedback
import 'package:provider/provider.dart';
import '../providers/flashdeck_provider.dart';
import '../providers/reading_provider.dart';

class TranslationSheet extends StatefulWidget {
  final void Function(String text) onSpeak;

  const TranslationSheet({super.key, required this.onSpeak});

  @override
  State<TranslationSheet> createState() => _TranslationSheetState();
}

class _TranslationSheetState extends State<TranslationSheet> {
  int? selectedDeckId;

  // Mock translation function
  String _getTranslation(String input) => "t($input)";

  // Mock definition function
  String _getDefinition(String input) => "d($input)";

  @override
  Widget build(BuildContext context) {
    // Watch providers to ensure the sheet updates instantly when a new word is tapped
    final readingProv = context.watch<ReadingProvider>();
    final deckProv = context.watch<FlashdeckProvider>();

    // Determine what text to display (word takes priority, then sentence)
    String activeText = readingProv.selectedWord ?? readingProv.selectedSentence ?? "No selection";

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Swipe-to-Close Handle
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: (details) {
              // Detection for downward swipe
              if (details.primaryDelta! > 7) {
                HapticFeedback.lightImpact(); // Subtle physical feedback
                context.read<ReadingProvider>().clearSelection();
              }
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => context.read<ReadingProvider>().clearSelection(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // --- BODY: Content & Tools ---
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Audio
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        activeText,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_up, color: Colors.indigo),
                      onPressed: () {
                        // callback to onspeak function with the active text
                        widget.onSpeak(activeText);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // Translation Section
                const Text(
                  "Translation:",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                Text(
                  _getTranslation(activeText),
                  style: const TextStyle(fontSize: 18, color: Colors.indigo, fontWeight: FontWeight.w500),
                ),

                const Divider(height: 30),

                // Definition Section
                const Text(
                  "Definition:",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                Text(
                  _getDefinition(activeText),
                  style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                ),

                const SizedBox(height: 30),

                // Flashcard Toolbar
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: selectedDeckId == null
                            ? null // Button disabled until a deck is chosen
                            : () {
                                // Add logic to save the flashcard here
                                context.read<ReadingProvider>().clearSelection();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Flashcard Created!")),
                                );
                              },
                        icon: const Icon(Icons.add),
                        label: const Text("Create Flashcard"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Deck Selector Dropdown
                    DropdownButton<int>(
                      hint: const Text("Select Deck"),
                      value: selectedDeckId,
                      icon: const Icon(Icons.arrow_drop_down_circle_outlined),
                      items: deckProv.decks.map((deck) {
                        return DropdownMenuItem<int>(
                          value: deck.id,
                          child: Text(deck.title),
                        );
                      }).toList(),
                      onChanged: (int? val) {
                        setState(() {
                          selectedDeckId = val;
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}