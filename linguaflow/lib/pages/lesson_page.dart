import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/pages/home_page.dart';
import 'package:linguaflow/providers/reading_provider.dart';
import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:linguaflow/providers/lesson_class.dart';
import 'package:linguaflow/components/translation_sheet.dart';
import 'package:linguaflow/providers/lesson_class.dart';


import 'package:flutter_tts/flutter_tts.dart';


class LessonPage extends StatefulWidget {
  final Lesson lesson;
  const LessonPage({super.key, required this.lesson});

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  final PageController _pageController = PageController();

  // initializing flutter text to speech service
  final FlutterTts _tts = FlutterTts();

  String _mapLanguage(String lang) {
    switch (lang) {
      case 'es':
        return 'es-ES';
      case 'fr':
        return 'fr-FR';
      case 'de':
        return 'de-DE';
      case 'it':
        return 'it-IT';
      case 'en':
        return 'en-US';
      default:
        return 'en-US';
    }
  }
  

  void _navigateToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  bool _ttsReady = false;

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  // initialize the text to speech with the language that the lesson is currently in
  Future<void> _initTts() async {

    await _tts.setLanguage(_mapLanguage(widget.lesson.languageLabel));
    await _tts.setPitch(1.0);
    await _tts.setSpeechRate(0.45);
    await _tts.awaitSpeakCompletion(true);

    _tts.setCompletionHandler(() {
      final readingProv = context.read<ReadingProvider>();
      final sentences = widget.lesson.sentences;

      if (!mounted || !readingProv.isPlaying) return;

      if (readingProv.currentSectionIndex < sentences.length - 1) {
        final nextIndex = readingProv.currentSectionIndex + 1;
        readingProv.setSection(nextIndex);
        _navigateToPage(nextIndex);
        _speakCurrentSection();
      } else {
        readingProv.togglePlay(); // stops playback at the end
      }
    });

    _tts.setErrorHandler((message) {
      debugPrint('TTS error: $message');
    });

    _ttsReady = true;
  }

  Future<void> _speakCurrentSection() async {
    final sentences = widget.lesson.sentences;

    if (!_ttsReady || sentences.isEmpty) return;

    final readingProv = context.read<ReadingProvider>();
    final currentText = sentences[readingProv.currentSectionIndex].fullText;

    await _tts.stop();
    await _tts.setLanguage(_mapLanguage(widget.lesson.languageLabel));
    await _tts.speak(currentText);
  }

  Future<void> _speakText(String text) async {
    if (!_ttsReady || text.isEmpty) return;

    await _tts.stop();
    await _tts.setLanguage(_mapLanguage(widget.lesson.languageLabel));
    await _tts.speak(text);
  }

  Future<void> _stopTts() async {
    await _tts.stop();
  }

  @override
  void dispose() {
    _tts.stop();
    _pageController.dispose();
    super.dispose();
  }

  // build the lesson page
  @override
  Widget build(BuildContext context) {
    final readingProv = context.watch<ReadingProvider>();

    // get the current lesson from the widget
    final lesson = widget.lesson;

    final sentences = lesson.sentences;

    if (sentences.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            lesson.lessonName,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('This lesson has no sentences yet.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Text(widget.lesson.lessonName, style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildMediaPlayer(readingProv, sentences.length),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) async { // enable speech when a page is turned if isPlaying is true
                    readingProv.setSection(index);

                    if (readingProv.isPlaying) {
                      await _speakCurrentSection();
                    }
                  },
                  //onPageChanged: (index) => readingProv.setSection(index),
                  itemCount: sentences.length,
                  itemBuilder: (context, index) => _buildTextSection(sentences[index]),
                ),
              ),
              // Swipe handle logic
              if (readingProv.selectedWord == null && readingProv.selectedSentence == null)
                _buildSwipeUpHandle(context, sentences[readingProv.currentSectionIndex]),
            ],
          ),
          
          _buildSideArrows(readingProv, sentences.length),

          if (readingProv.selectedWord != null || readingProv.selectedSentence != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: TranslationSheet(onSpeak: _speakText,),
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
                  onPressed: () async {
                    prov.togglePlay();
                    // if the provider is set to playing, speak 
                    if (prov.isPlaying) {
                      await _speakCurrentSection();
                    } else {
                      await _stopTts();
                    }

                    setState(() {});
                  },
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

  Widget _buildTextSection(Sentence sentence) {
    final readingProv = context.read<ReadingProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
      child: Wrap(
        spacing: 8,
        runSpacing: 12,
        children: sentence.tokens.map((token) {
          return GestureDetector(
            onTap: () => readingProv.selectWordToken(token), 
            onLongPress: () => readingProv.selectSentenceObject(sentence),
            child: Text(
              token.original,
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

  Widget _buildSwipeUpHandle(BuildContext context, Sentence currentSentence) {
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        // Detection for upward swipe
        if (details.primaryDelta! < -10) {
          final readingProv = context.read<ReadingProvider>();
          
          // Use the new object-based selection method
          readingProv.selectSentenceObject(currentSentence);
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
              style: TextStyle(
                fontSize: 12, 
                color: Colors.indigo.withOpacity(0.7), 
                fontWeight: FontWeight.bold
              )
            ),
          ],
        ),
      ),
    );
  }
}