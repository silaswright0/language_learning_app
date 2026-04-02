import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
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

  @override
  Widget build(BuildContext context) {
    final readingProv = context.watch<ReadingProvider>();
    final deckProv = context.watch<FlashdeckProvider>();

    // Logic to extract data from the provider
    String displayOriginal = "";
    String displayTranslation = "";
    String displayDefinition = "";

    if (readingProv.selectedWordToken != null) {
      final token = readingProv.selectedWordToken!;
      displayOriginal = token.original;
      displayTranslation = token.translation;
      displayDefinition = token.definition;
    } else if (readingProv.selectedSentenceObject != null) {
      final sentence = readingProv.selectedSentenceObject!;
      displayOriginal = sentence.fullText;
      displayTranslation = readingProv.selectedSentenceObject?.sentenceTranslation ?? "Tap a word for a specific translation";
      displayDefinition = "Tap a word for a specific definition.";
    }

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
          // The Swipe Handle logic
          _buildSwipeCloseHandle(context),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The Header (Title + Volume)
                _buildHeader(displayOriginal),
                
                const SizedBox(height: 15),

                const Text("Translation:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                Text(
                  displayTranslation,
                  style: const TextStyle(fontSize: 18, color: Colors.indigo, fontWeight: FontWeight.w500),
                ),

                const Divider(height: 30),

                const Text("Definition:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                Text(
                  displayDefinition,
                  style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                ),

                const SizedBox(height: 30),

                // The Flashcard logic
                _buildFlashcardToolbar(context, deckProv),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // HELPER UI METHODS

  Widget _buildSwipeCloseHandle(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (details) {
        if (details.primaryDelta! > 7) {
          HapticFeedback.lightImpact();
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
    );
  }

  Widget _buildHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.volume_up, color: Colors.indigo),
          onPressed: () {
            final readingProv = context.read<ReadingProvider>();
            
            final text = readingProv.selectedWord
                ?? readingProv.selectedSentence
                ?? "";

            widget.onSpeak(text);
          },
        ),
      ],
    );
  }

  Widget _buildFlashcardToolbar(BuildContext context, FlashdeckProvider deckProv) {
    final readingProv = context.read<ReadingProvider>();
    
    // Check if we have a word selected (not a sentence)
    final bool canSave = selectedDeckId != null && readingProv.selectedWordToken != null;

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: !canSave
                ? null // Button is disabled if no deck is selected OR no word is selected
                : () {
                    final token = readingProv.selectedWordToken!;

                    // Add the specific word token data to the deck
                    deckProv.addCard(
                      selectedDeckId!, 
                      token.original, 
                      token.translation,
                    );

                    // UI Feedback and Cleanup
                    readingProv.clearSelection();
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Saved '${token.original}' to ${deckProv.decks.firstWhere((d) => d.id == selectedDeckId).title}"),
                        backgroundColor: Colors.green[800],
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
            icon: const Icon(Icons.add),
            // Dynamic label to guide the user
            label: Text(readingProv.selectedWordToken != null 
              ? "Create Flashcard" 
              : "Select a word to save"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey[200],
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
    );
  }
}