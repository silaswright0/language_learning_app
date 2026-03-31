import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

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

  // use the wikidata API for translations and set default source language to french (since devs are Canadian :) )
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

      Future<String>? sentenceTask;
      if (rawWords.length > 1) {
        sentenceTask = getFullSentenceTranslation(s, _selectedLanguage);
      }

      for (String s in rawSentences) {
        List<String> rawWords = s.trim().split(RegExp(r'\s+'));
        
        // Parallel processing: Start all word lookups at once for this sentence
        List<WordToken> tokens = await Future.wait(rawWords.map((word) async {
          String cleanWord = word.replaceAll(RegExp(r'[^\w\s,]'), '');

          String translation = await getTranslation(cleanWord);
          String defitition = await getDefinition(translation);
          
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
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
                // 2. Language Dropdown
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
                // Capture references here too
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
                          // Perform the logic and then pop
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