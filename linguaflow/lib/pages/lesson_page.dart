import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/pages/home_page.dart';
import '../providers/reading_provider.dart';
import '../components/translation_sheet.dart';


class LessonPage extends StatefulWidget {
  const LessonPage({super.key});

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  final PageController _pageController = PageController();
  
  final List<String> sections = [
    "El aprendizaje de idiomas es una aventura increíble que abre nuevas puertas al mundo. Cada palabra cuenta.",
    "Cuando viajas, hablar el idioma local cambia tu perspectiva por completo. Es la llave a la cultura.",
    "No tengas miedo de cometer errores. Los errores son simplemente pasos hacia la fluidez total."
  ];

  // Logic to sync PageView and ReadingProvider
  void _navigateToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final readingProv = context.watch<ReadingProvider>();

    return Scaffold(
      appBar: AppBar(
        // HOME BUTTON
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () {
            // Clears the stack and moves to HomePage
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
              (route) => false, 
            );
          },
        ),
        title: const Text("Media 1"),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildMediaPlayer(readingProv, sections.length),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) => readingProv.setSection(index),
                  itemCount: sections.length,
                  itemBuilder: (context, index) => _buildTextSection(sections[index]),
                ),
              ),
              // Swipe handle only appears when nothing is selected
              if (readingProv.selectedWord == null && readingProv.selectedSentence == null)
                _buildSwipeUpHandle(context),
            ],
          ),
          
          _buildSideArrows(readingProv, sections.length),

          // PERSISTENT TRANSLATION SHEET
          if (readingProv.selectedWord != null || readingProv.selectedSentence != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: const TranslationSheet(),
            ),
        ],
      ),
    );
  }

  // *** UI HELPER METHODS ***

  Widget _buildMediaPlayer(ReadingProvider prov, int totalSections) {
    double progress = ((prov.currentSectionIndex + 1) / totalSections).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: prov.currentSectionIndex > 0 
                  ? () => _navigateToPage(prov.currentSectionIndex - 1) 
                  : null,
              ),
              IconButton(
                icon: Icon(prov.isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () => prov.togglePlay(),
                iconSize: 32,
              ),
              IconButton(
                icon: const Icon(Icons.skip_next),
                onPressed: prov.currentSectionIndex < totalSections - 1 
                  ? () => _navigateToPage(prov.currentSectionIndex + 1) 
                  : null,
              ),
            ],
          ),
          Slider(
            value: progress,
            onChanged: (val) {
              int targetPage = (val * totalSections).floor().clamp(0, totalSections - 1);
              _navigateToPage(targetPage);
            },
            activeColor: Colors.indigo,
          ),
        ],
      ),
    );
  }

  Widget _buildTextSection(String text) {
    final readingProv = context.read<ReadingProvider>();
    List<String> words = text.split(" ");

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Wrap(
        spacing: 6,
        runSpacing: 10,
        children: words.map((word) {
          return GestureDetector(
            onTap: () => readingProv.selectWord(word),
            onLongPress: () => readingProv.selectSentence(text),
            child: Text(
              word,
              style: const TextStyle(fontSize: 20, height: 1.6),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSideArrows(ReadingProvider prov, int totalSections) {
    return Positioned.fill(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (prov.currentSectionIndex > 0)
            IconButton(
              icon: const Icon(Icons.chevron_left, size: 40, color: Colors.grey),
              onPressed: () => _navigateToPage(prov.currentSectionIndex - 1),
            )
          else 
            const SizedBox(width: 48),
            
          if (prov.currentSectionIndex < totalSections - 1)
            IconButton(
              icon: const Icon(Icons.chevron_right, size: 40, color: Colors.grey),
              onPressed: () => _navigateToPage(prov.currentSectionIndex + 1),
            )
          else 
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildSwipeUpHandle(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        if (details.primaryDelta! < -10) {
          final readingProv = context.read<ReadingProvider>();
          readingProv.selectSentence(sections[readingProv.currentSectionIndex]);
        }
      },
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.keyboard_arrow_up),
            Text("Swipe up to translate section", style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}