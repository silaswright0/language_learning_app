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
        title: const Text("Media 1", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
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
              // Swipe handle logic
              if (readingProv.selectedWord == null && readingProv.selectedSentence == null)
                _buildSwipeUpHandle(context),
            ],
          ),
          
          _buildSideArrows(readingProv, sections.length),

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
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.indigo.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous, color: Colors.indigo),
                onPressed: prov.currentSectionIndex > 0 
                  ? () => _navigateToPage(prov.currentSectionIndex - 1) 
                  : null,
              ),
              CircleAvatar(
                backgroundColor: Colors.indigo,
                radius: 24,
                child: IconButton(
                  icon: Icon(prov.isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
                  onPressed: () => prov.togglePlay(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next, color: Colors.indigo),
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
            inactiveColor: Colors.indigo.withOpacity(0.1),
          ),
        ],
      ),
    );
  }

  Widget _buildTextSection(String text) {
    final readingProv = context.read<ReadingProvider>();
    List<String> words = text.split(" ");

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
      child: Wrap(
        spacing: 8,
        runSpacing: 12,
        children: words.map((word) {
          return GestureDetector(
            onTap: () => readingProv.selectWord(word),
            onLongPress: () => readingProv.selectSentence(text),
            child: Text(
              word,
              style: const TextStyle(
                fontSize: 22,
                height: 1.6,
                color: Colors.black87,
              ),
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
          _arrowButton(
            icon: Icons.chevron_left,
            onPressed: prov.currentSectionIndex > 0 
              ? () => _navigateToPage(prov.currentSectionIndex - 1) 
              : null,
          ),
          _arrowButton(
            icon: Icons.chevron_right,
            onPressed: prov.currentSectionIndex < totalSections - 1 
              ? () => _navigateToPage(prov.currentSectionIndex + 1) 
              : null,
          ),
        ],
      ),
    );
  }

  Widget _arrowButton({required IconData icon, VoidCallback? onPressed}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: Icon(icon, size: 40, color: onPressed == null ? Colors.transparent : Colors.grey.withOpacity(0.5)),
        onPressed: onPressed,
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
        height: 70,
        decoration: BoxDecoration(
          color: Colors.indigo.withOpacity(0.05),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: Colors.indigo.withOpacity(0.1))),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.keyboard_arrow_up, color: Colors.indigo),
            Text(
              "Swipe up to translate section", 
              style: TextStyle(fontSize: 12, color: Colors.indigo.withOpacity(0.7), fontWeight: FontWeight.bold)
            ),
          ],
        ),
      ),
    );
  }
}