import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:linguaflow/providers/lesson_class.dart';
import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:provider/provider.dart';

class UploadPage extends StatelessWidget {
  const UploadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: const Text('Upload Media'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _pickAndUploadDeviceMedia(context),
              child: const Text('Import from device'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                _showWebImportDialog(context);
              },
              child: const Text('Import from web'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _pickAndUploadDeviceMedia(BuildContext context) async {
  final lessonsProvider = context.read<LessonsProvider>();
  final result = await FilePicker.platform.pickFiles(
    withData: true,
  );

  if (result == null || result.files.isEmpty) {
    return;
  }

  final file = result.files.first;
  final bytes = file.bytes;
  if (bytes == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to read the selected file.')),
      );
    }
    return;
  }

  final lessonName = file.name.split('.').first;
  await lessonsProvider.addUploadedLesson(
    lessonName: lessonName,
    fileName: file.name,
    bytes: bytes,
  );

  if (!context.mounted) {
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Uploaded ${file.name}')),
  );
}

void _showWebImportDialog(BuildContext context) {
  final nameController = TextEditingController();
  final urlController = TextEditingController();

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Import Web Media'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Lesson title',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: urlController,
            decoration: const InputDecoration(
              labelText: 'URL',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('cancel'),
        ),
        TextButton(
          onPressed: () async {
            final lessonName = nameController.text.trim().isEmpty
                ? 'New Media'
                : nameController.text.trim();

            await context.read<LessonsProvider>().addLesson(
              Lesson(
                lessonName: lessonName,
                sourceType: 'web',
                sourceValue: urlController.text.trim(),
              ),
            );

            if (!context.mounted) {
              return;
            }

            Navigator.pop(context);
          },
          child: const Text('upload'),
        ),
      ],
    ),
  );
}
