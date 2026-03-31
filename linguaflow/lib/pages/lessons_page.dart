import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/pages/home_page.dart';
import 'package:linguaflow/pages/upload_page.dart';
import 'package:linguaflow/pages/lesson_page.dart';


import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:linguaflow/providers/reading_provider.dart';


class LessonsPage extends StatelessWidget { 
    const LessonsPage({super.key});

    @override
    Widget build(BuildContext context) {
        final lessons = context.watch<LessonsProvider>().lessons;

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
                title: const Text("Lessons Library", style: TextStyle(fontWeight: FontWeight.bold)),
                centerTitle: true,
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                elevation: 0,
            ),
            body: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        Expanded(
                            child: ListView.builder(
                                itemCount: lessons.length,
                                itemBuilder: (context, index) {
                                    return Card(
                                        child: ListTile(
                                            title: Text(lessons[index].lessonName),
                                            onTap: () {
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (context) => LessonPage(lesson: lessons[index]),
                                                    ),
                                                );
                                            },
                                            trailing: PopupMenuButton<String>(
                                                // menu to show a remove and edit icon
                                                onSelected: (value) {
                                                    if (value == 'edit') {
                                                        final controller = TextEditingController(
                                                            text: lessons[index].lessonName,
                                                        );

                                                        showDialog(
                                                            context: context,
                                                            builder: (context) {
                                                                return AlertDialog(
                                                                    title: const Text("Edit"),
                                                                    content: Column(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        children: [
                                                                            const Text("Change the name of your media here."),
                                                                            const SizedBox(height: 10),
                                                                            TextFormField(
                                                                                controller: controller,
                                                                                decoration: const InputDecoration(
                                                                                    border: UnderlineInputBorder(),
                                                                                    labelText: 'Enter a new title',
                                                                                ),
                                                                            ),
                                                                        ],
                                                                    ),
                                                                    actions: [
                                                                        TextButton(
                                                                            onPressed: () {
                                                                                Navigator.pop(context);
                                                                            },
                                                                            child: const Text("Cancel"),
                                                                        ),
                                                                        TextButton(
                                                                            onPressed: () {
                                                                                context.read<LessonsProvider>().renameLesson(
                                                                                    lessons[index],
                                                                                    controller.text,
                                                                                );
                                                                                Navigator.pop(context);
                                                                            },
                                                                            child: const Text("Save"),
                                                                        ),
                                                                    ],
                                                                );
                                                            },
                                                        );
                                                    } else if (value == 'delete') {
                                                        // remove the lesson from the provider
                                                        context.read<LessonsProvider>().removeLesson(lessons[index]);
                                                    }
                                                },
                                                itemBuilder: (context) => [
                                                    const PopupMenuItem(
                                                        value: 'edit',
                                                        child: Row(
                                                            children: [
                                                                Icon(Icons.edit),
                                                                SizedBox(width: 8),
                                                                Text('Edit'),
                                                            ],
                                                        ),
                                                    ),
                                                    const PopupMenuItem(
                                                        value: 'delete',
                                                        child: Row(
                                                            children: [
                                                                Icon(Icons.delete),
                                                                SizedBox(width: 8),
                                                                Text('Delete'),
                                                            ],
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ),
                                    );
                                },
                            ),
                        ),
                        
                        Padding(
                            padding: const EdgeInsets.only(bottom: 40.0, left: 24.0, right: 24.0), // Margins from bottom and sides
                            child: SizedBox(
                                width: double.infinity, // Makes the button span the width of the page
                                height: 60,
                                child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.indigo,
                                    foregroundColor: Colors.white,
                                    elevation: 5,
                                    shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16), // Rounded corners
                                    ),
                                ),
                                onPressed: () {
                                    Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => UploadFilePage(),
                                    ),
                                    );
                                },
                                child: const Text(
                                    'Upload Media',
                                    style: TextStyle(
                                    fontSize: 18, 
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.1,
                                    ),
                                ),
                                ),
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}
