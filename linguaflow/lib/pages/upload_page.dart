import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:linguaflow/providers/lesson_class.dart';

class UploadPage extends StatelessWidget {
  const UploadPage({super.key});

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

      String fileName = result.files.single.name;
      String content = '';

      if (result.files.single.bytes != null) {
        content = String.fromCharCodes(result.files.single.bytes!);
      } else if (result.files.single.path != null) {
        content = await File(result.files.single.path!).readAsString();
      }

      final newLesson = Lesson(lessonName: fileName);
      newLesson.setLessonText(content);
      
      // Use the pre-captured provider
      provider.addLesson(newLesson);
      
      // Use the pre-captured messenger
      messenger.showSnackBar(
        SnackBar(content: Text('Uploaded: $fileName')),
      );

    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Error reading file')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Media')),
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
                // 2. Capture references here too for consistency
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