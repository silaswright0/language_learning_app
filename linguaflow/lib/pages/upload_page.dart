import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'package:linguaflow/providers/lesson_class.dart';
import 'package:linguaflow/providers/lessons_provider.dart';

class UploadFilePage extends StatefulWidget {
  const UploadFilePage({super.key});

  @override
  State<UploadFilePage> createState() => _UploadFilePageState();
}

class _UploadFilePageState extends State<UploadFilePage> {
  bool _isLoading = false;
  String _selectedLanguage = 'fr';
  final Map<String, String> _languages = {
    'French': 'fr',
    'Spanish': 'es',
    'German': 'de',
    'Italian': 'it',
    'Portuguese': 'pt',
  };

  Future<String> getDefinition(String word) async {
    final url = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$word');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List<dynamic>;
        return data[0]['meanings'][0]['definitions'][0]['definition'];
      }
      return 'Definition not found.';
    } catch (e) {
      return 'Error: $e';
    }
  }

  String backupTranslationTool(String word, String originalSentence, String translatedSentence) {
    final candidates = translatedSentence
        .split(RegExp(r'[\s+,]'))
        .map((w) => w.replaceAll(RegExp(r'[^\w]'), ''))
        .where((w) => w.isNotEmpty)
        .toList();

    if (candidates.isEmpty) return 'having trouble translating this one...';

    String bestMatch = 'having trouble translating this one...';
    double highestScore = -1.0;

    for (final candidate in candidates) {
      double score = LinguaflowMatcher.similarityScore(word, candidate);
      if (candidate.toLowerCase().startsWith(word.toLowerCase()[0])) {
        score += 0.1;
      }
      if (score > highestScore) {
        highestScore = score;
        bestMatch = candidate;
      }
    }

    return (highestScore > 0.4) ? '$bestMatch**' : 'having trouble translating this one...';
  }

  Future<String> getTranslation(String word, {String sourceLang = 'fr'}) async {
    final baseUrl = 'https://www.wikidata.org/w/api.php';
    final url = Uri.parse('$baseUrl?action=wbsearchentities&search=${Uri.encodeComponent(word)}&language=$sourceLang&uselang=en&format=json&limit=1&type=item');

    try {
      final response = await http.get(url, headers: {'User-Agent': 'linguaflow/1.0'});
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final searchResults = data['search'] as List<dynamic>? ?? [];
        if (searchResults.isNotEmpty) {
          return searchResults[0]['label'];
        }
      }
    } catch (e) {
      return 'Error: $e';
    }
    return 'No match found.';
  }

  Future<String> getContextualTranslation({required String word, required String sentenceContext, String? translatedContext}) async {
    final dictionaryResult = await getTranslation(word, sourceLang: _selectedLanguage);
    if (translatedContext == null) return dictionaryResult;
    if (translatedContext.toLowerCase().contains(dictionaryResult.toLowerCase())) {
      return dictionaryResult;
    }
    return backupTranslationTool(word, sentenceContext, translatedContext);
  }

  Future<String> getFullSentenceTranslation(String text, String sourceLang) async {
    final url = Uri.parse('https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=$sourceLang|en&de=swrigh24@uoguelph.ca');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final matches = data['matches'] as List<dynamic>? ?? [];
        if (matches.isNotEmpty) {
          matches.sort((a, b) {
            final qualityA = double.tryParse(a['quality'].toString()) ?? 0;
            final qualityB = double.tryParse(b['quality'].toString()) ?? 0;
            return qualityB.compareTo(qualityA);
          });
          return matches.first['translation'];
        }
        return data['responseData']['translatedText'] ?? 'Translation unavailable';
      }
    } catch (_) {}
    return 'Could not translate phrase.';
  }

  Future<void> _pickAndUploadFile(BuildContext context) async {
    final provider = context.read<LessonsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['txt'], withData: true);
      if (result == null) return;
      setState(() => _isLoading = true);

      final file = result.files.single;
      final fileName = file.name;
      Uint8List bytes;
      String content;

      if (file.bytes != null) {
        bytes = file.bytes!;
        content = utf8.decode(bytes);
      } else if (file.path != null) {
        bytes = await File(file.path!).readAsBytes();
        content = utf8.decode(bytes);
      } else {
        throw Exception('Unable to read the selected file.');
      }

      final newLesson = Lesson(lessonName: fileName, languageLabel: _selectedLanguage);
      final rawSentences = content.split(RegExp(r'(?<=[.!?])\s+'));
      final processedSentences = <Sentence>[];

      for (final sentenceText in rawSentences) {
        final rawWords = sentenceText.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).toList();
        if (rawWords.isEmpty) continue;

        Future<String>? sentenceTask;
        if (rawWords.length > 1) {
          sentenceTask = getFullSentenceTranslation(sentenceText, _selectedLanguage);
        }

        final tokens = await Future.wait(rawWords.map((word) async {
          final cleanWord = word.replaceAll(RegExp(r'[^\w\s,]'), '');
          final resolvedContext = await sentenceTask;
          final translation = await getContextualTranslation(word: cleanWord, sentenceContext: sentenceText, translatedContext: resolvedContext);
          final cleanTranslation = translation.endsWith('**') ? translation.substring(0, translation.length - 2) : translation;
          final definition = await getDefinition(cleanTranslation);
          return WordToken(original: word, translation: translation, definition: definition);
        }));

        final sentence = Sentence(tokens: tokens);
        if (sentenceTask != null) {
          sentence.setTranslation(await sentenceTask);
        }
        processedSentences.add(sentence);
      }

      newLesson.setSentences(processedSentences);
      await provider.addUploadedLesson(lesson: newLesson, fileName: fileName, bytes: bytes);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('Uploaded and saved: $fileName')));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('Error processing file content')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLoading ? 'Processing...' : 'Upload Media')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.indigo))
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Select Source Language:', style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: _selectedLanguage,
                    items: _languages.entries.map((entry) => DropdownMenuItem(value: entry.value, child: Text(entry.key))).toList(),
                    onChanged: (value) => setState(() => _selectedLanguage = value!),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(onPressed: () => _pickAndUploadFile(context), child: const Text('Import from device')),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      final provider = context.read<LessonsProvider>();
                      final messenger = ScaffoldMessenger.of(context);
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Import Web Media'),
                          content: const Text('Insert your URL here.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('cancel')),
                            TextButton(
                              onPressed: () {
                                provider.addLesson(Lesson(lessonName: 'New Web Media', languageLabel: _selectedLanguage, sourceType: 'web', sourceValue: 'manual-entry'));
                                Navigator.pop(dialogContext);
                                messenger.showSnackBar(const SnackBar(content: Text('Added Web Media')));
                              },
                              child: const Text('upload'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Import from web'),
                  ),
                ],
              ),
            ),
    );
  }
}

class LinguaflowMatcher {
  static String normalize(String text) {
    String str = text.toLowerCase().trim();
    final accentMap = {
      '[àáâãäå]': 'a',
      '[èéêë]': 'e',
      '[ìíîï]': 'i',
      '[òóôõöø]': 'o',
      '[ùúûü]': 'u',
      '[ñ]': 'n',
      '[ç]': 'c',
      '[ß]': 'ss',
      '[ÿ]': 'y',
    };
    accentMap.forEach((pattern, replacement) {
      str = str.replaceAll(RegExp(pattern), replacement);
    });
    return str.replaceAll(RegExp(r'[^\w\s]'), '');
  }

  static int distance(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;
    final v0 = List<int>.generate(t.length + 1, (i) => i);
    final v1 = List<int>.filled(t.length + 1, 0);
    for (int i = 0; i < s.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < t.length; j++) {
        final cost = (s[i] == t[j]) ? 0 : 1;
        v1[j + 1] = [v1[j] + 1, v0[j + 1] + 1, v0[j] + cost].reduce(min);
      }
      for (int j = 0; j <= t.length; j++) {
        v0[j] = v1[j];
      }
    }
    return v1[t.length];
  }

  static double similarityScore(String s1, String s2) {
    final n1 = normalize(s1);
    final n2 = normalize(s2);
    final dist = distance(n1, n2);
    final maxLen = n1.length > n2.length ? n1.length : n2.length;
    if (maxLen == 0) return 1.0;
    return 1.0 - (dist / maxLen);
  }
}

