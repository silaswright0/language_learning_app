import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:math';

import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:linguaflow/providers/lesson_class.dart';

class UploadFilePage extends StatefulWidget {
  @override
  _UploadFilePageState createState() => _UploadFilePageState();
}

class _UploadFilePageState extends State<UploadFilePage> {
  bool _isLoading = false;
  Lesson? _processedLesson;

  // Added source language state
  String _selectedLanguage = 'fr';
  final Map<String, String> _languages = {
    'French': 'fr',
    'Spanish': 'es',
    'German': 'de',
    'Italian': 'it',
    'Portuguese': 'pt',
  };

  // use free dictionary api for definition
  Future<String> getDefinition(String word) async {
    final url = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$word');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        // Navigate the JSON tree: First entry -> first meaning -> first definition
        return data[0]['meanings'][0]['definitions'][0]['definition'];
      }
      return "Definition not found.";
    } catch (e) {
      return "Error: $e";
    }
  }

  //function for when all else fails works on european languages best
  String backupTranslationTool(String word, String originalSentence, String translatedSentence) {
    // Clean the sentence into individual candidate words
    List<String> candidates = translatedSentence
        .split(RegExp(r'[\s+,]'))
        .map((w) => w.replaceAll(RegExp(r'[^\w]'), ''))
        .where((w) => w.isNotEmpty)
        .toList();

    if (candidates.isEmpty) return "having trouble translating this one...";

    String bestMatch = "having trouble translating this one...";
    double highestScore = -1.0;

    // Scan every word in the translation for visual similarity
    for (String candidate in candidates) {
      double score = LinguaflowMatcher.similarityScore(word, candidate);

      //  If they start with the same letter, it's significantly more likely to be the same word in European languages.
      if (candidate.toLowerCase().startsWith(word.toLowerCase()[0])) {
        score += 0.1;
      }

      if (score > highestScore) {
        highestScore = score;
        bestMatch = candidate;
      }
    }

    // Safety Threshold
    // If the best match is less than 40% similar, it's probably a random guess.
    return (highestScore > 0.4) ? (bestMatch+"**") : "having trouble translating this one...";
  }

  // for basic words use the wikidata API for translations and set default source language to french (since devs are Canadian :) )
  Future<String> getTranslation(String word, {String sourceLang = 'fr'}) async {
    final String baseUrl = "https://www.wikidata.org/w/api.php";
    final url = Uri.parse('$baseUrl?action=wbsearchentities'
        '&search=${Uri.encodeComponent(word)}'
        '&language=$sourceLang'
        '&uselang=en'
        '&format=json'
        '&limit=1'
        '&type=item');

    try {
      final response = await http.get(url, headers: {
        'User-Agent': 'linguaflow/1.0 (swrigh24@uoguelph.ca)',
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List searchResults = data['search'] ?? [];
        if (searchResults.isNotEmpty) {
          return searchResults[0]['label'];
        }
      }
    } catch (e) {
      return "Error: $e";
    }
    return "No match found.";
  }

  //this is our main translation function that takes in context (oringinal and translated sentences)
  Future<String> getContextualTranslation({
    required String word, 
    required String sentenceContext, 
    String? translatedContext
  }) async {
    // Get the "standard" dictionary translation
    String dictionaryResult = await getTranslation(word);

    // If we don't have a full sentence to compare against, return dictionary result
    if (translatedContext == null) return dictionaryResult;

    // Check if the dictionary result is actually inside the full translation
    if (translatedContext.toLowerCase().contains(dictionaryResult.toLowerCase())) {
      return dictionaryResult;
    }

    // If the dictionary result isnt in the sentence, throw a hail mary with simple string comparison to translated sentence
    return backupTranslationTool(word,sentenceContext,translatedContext);
  }

  // function to translate full sentences using mymemory (rate limited but no API key)
  Future<String> getFullSentenceTranslation(String text, String sourceLang) async {
    // Adding 'de' (email) triggers higher quality machine translation fallbacks
    final url = Uri.parse(
      'https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(text)}&langpair=$sourceLang|en&de=swrigh24@uoguelph.ca'
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List matches = data['matches'] ?? [];

        if (matches.isNotEmpty) {
          // Sort matches by quality (highest first)
          matches.sort((a, b) {
            double qualityA = double.tryParse(a['quality'].toString()) ?? 0;
            double qualityB = double.tryParse(b['quality'].toString()) ?? 0;
            return qualityB.compareTo(qualityA);
          });

          // Take the one with the best quality
          return matches.first['translation'];
        }
        
        return data['responseData']['translatedText'] ?? "Translation unavailable";
      }
    } catch (e) {
      print("Sentence translation error: $e");
    }
    return "Could not translate phrase.";
  }

  Future<void> _pickAndUploadFile(
    BuildContext context, 
    LessonsProvider provider, 
    ScaffoldMessengerState messenger
  ) async {
    
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt'],
        withData: true,
      );

      if (result == null) return;
      // Start Loading State
      setState(() => _isLoading = true);

      String fileName = result.files.single.name;
      String content = '';

      if (result.files.single.bytes != null) {
        content = utf8.decode(result.files.single.bytes!); // More robust for text
      } else if (result.files.single.path != null) {
        content = await File(result.files.single.path!).readAsString();
      }

      // Create the Lesson instance
      final newLesson = Lesson(lessonName: fileName);

      // Parse text into the new Sentence/Token structure
      // We do this logic here to keep the Lesson class purely as a data model
      List<String> rawSentences = content.split(RegExp(r'(?<=[.!?])\s+'));
      List<Sentence> processedSentences = [];

      for (String s in rawSentences) {
        List<String> rawWords = s.trim().split(RegExp(r'\s+'));
        
        Future<String>? sentenceTask;
        if (rawWords.length > 1) {
          sentenceTask = getFullSentenceTranslation(s, _selectedLanguage);
        }

        // Parallel processing: Start all word lookups at once for this sentence
        List<WordToken> tokens = await Future.wait(rawWords.map((word) async {
          String cleanWord = word.replaceAll(RegExp(r'[^\w\s,]'), '');

          final String? resolvedContext = await sentenceTask;

          String translation = await getContextualTranslation(
            word: cleanWord, 
            sentenceContext: s, 
            translatedContext: resolvedContext
          );

          String cleanTranslation = translation.endsWith('**') ? translation.substring(0, translation.length - 2) : translation;
          String definition = await getDefinition(cleanTranslation);
          
          return WordToken(
            original: word,
            translation: translation,
            definition: definition,
          );
        }));

        final sentence = Sentence (tokens: tokens);

        if(sentenceTask != null){
          sentence.setTranslation(await sentenceTask);
        }

        processedSentences.add(sentence);
      }

      // Update the lesson and provider
      newLesson.setSentences(processedSentences);
      provider.addLesson(newLesson);
      
      messenger.showSnackBar(
        SnackBar(content: Text('Uploaded and processed: $fileName')),
      );

    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Error processing file content')),
      );
    } finally {
      // End Loading State
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLoading ? 'Processing...' : 'Upload Media')),
      // Loading Spinner Logic
      body: _isLoading 
        ? const Center(
            child: CircularProgressIndicator(
              color: Colors.indigo,
            ),
          )  
        : Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Language Dropdown
                const Text("Select Source Language:", style: TextStyle(fontWeight: FontWeight.bold)),
                DropdownButton<String>(
                  value: _selectedLanguage,
                  items: _languages.entries.map((e) {
                    return DropdownMenuItem(value: e.value, child: Text(e.key));
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedLanguage = val!),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    final provider = context.read<LessonsProvider>();
                    final messenger = ScaffoldMessenger.of(context);
                    _pickAndUploadFile(context, provider, messenger);
                  },
                  child: const Text("Import from device"),
                ),

            const SizedBox(height: 20), // Adds a little space between buttons

            ElevatedButton(
              onPressed: () {
                // 2. Capture references here too
                final provider = context.read<LessonsProvider>();
                final messenger = ScaffoldMessenger.of(context);

                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text("Import Web Media"),
                    content: const Text("Insert your URL here."),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text("cancel"),
                      ),
                      TextButton(
                        onPressed: () {
                          // 3. Perform the logic and then pop
                          provider.addLesson(Lesson(lessonName: "New Web Media"));
                          Navigator.pop(dialogContext);
                          
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Added Web Media')),
                          );
                        },
                        child: const Text("upload"),
                      ),
                    ],
                  ),
                );
              },
              child: const Text("Import from web"),
            ),
          ],
        ),
      ),
    );
  }
}

//class to help translate when APIs fail (works on latin derived languages using only string comparison!)
class LinguaflowMatcher {
  /// Normalizes European text by removing accents and special characters.
  static String normalize(String text) {
    String str = text.toLowerCase().trim();

    // Mapping common European accented characters to their base versions
    final Map<String, String> accentMap = {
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

    // Remove remaining non-word characters except spaces
    return str.replaceAll(RegExp(r'[^\w\s]'), '');
  }

  /// Standard Levenshtein Distance algorithm
  static int distance(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    List<int> v0 = List<int>.generate(t.length + 1, (i) => i);
    List<int> v1 = List<int>.filled(t.length + 1, 0);

    for (int i = 0; i < s.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < t.length; j++) {
        int cost = (s[i] == t[j]) ? 0 : 1;
        v1[j + 1] = [v1[j] + 1, v0[j + 1] + 1, v0[j] + cost].reduce((a, b) => a < b ? a : b);
      }
      for (int j = 0; j <= t.length; j++) v0[j] = v1[j];
    }
    return v1[t.length];
  }

  /// Returns a similarity score between 0.0 and 1.0
  static double similarityScore(String s1, String s2) {
    String n1 = normalize(s1);
    String n2 = normalize(s2);
    
    int dist = distance(n1, n2);
    int maxLen = n1.length > n2.length ? n1.length : n2.length;
    
    if (maxLen == 0) return 1.0;
    return 1.0 - (dist / maxLen);
  }
}