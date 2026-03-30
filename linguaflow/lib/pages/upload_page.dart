import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';

import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:linguaflow/providers/lesson_class.dart';

class UploadFilePage extends StatefulWidget {
  @override
  _UploadFilePageState createState() => _UploadFilePageState();
}

class _UploadFilePageState extends State<UploadFilePage> {
  bool _isLoading = false;
  Lesson? _processedLesson;

  // Placeholder functions for now
  Future<String> getDefinition(String word) async {
    await Future.delayed(Duration(milliseconds: 10)); // Simulate minor delay
    return "Definition of $word";
  }

  Future<String> getTranslation(String word) async {
    await Future.delayed(Duration(milliseconds: 10)); // Simulate minor delay
    return "Traducción de $word";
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

      // 1. Create the Lesson instance
      final newLesson = Lesson(lessonName: fileName);

      // 2. Parse text into the new Sentence/Token structure
      // We do this logic here to keep the Lesson class purely as a data model
      List<String> rawSentences = content.split(RegExp(r'(?<=[.!?])\s+'));
      List<Sentence> processedSentences = [];

      for (String s in rawSentences) {
        List<String> rawWords = s.trim().split(RegExp(r'\s+'));
        
        // Parallel processing: Start all word lookups at once for this sentence
        List<WordToken> tokens = await Future.wait(rawWords.map((word) async {
          String cleanWord = word.replaceAll(RegExp(r'[^\w\s]'), '');
          
          return WordToken(
            original: word,
            translation: await getTranslation(cleanWord),
            definition: await getDefinition(cleanWord),
          );
        }));

        processedSentences.add(Sentence(tokens: tokens));
      }

      // 3. Update the lesson and provider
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
            ElevatedButton(
              onPressed: () {
                final provider = context.read<LessonsProvider>();
                final messenger = ScaffoldMessenger.of(context);

                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text("Import Downloaded Media"),
                    content: const Text("Import your .txt transcript here."),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text("cancel"),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _pickAndUploadFile(context, provider, messenger);
                        },
                        child: const Text("upload"),
                      ),
                    ],
                  ),
                );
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