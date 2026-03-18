import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/pages/home_page.dart';
import 'package:linguaflow/pages/upload_page.dart';

import 'package:linguaflow/providers/lessons_provider.dart';


class LessonsPage extends StatelessWidget { 
    const LessonsPage({super.key});

    @override
    Widget build(BuildContext context) {
        final lessons = context.watch<LessonsProvider>().lessons;

        return Scaffold(
            appBar: AppBar(
                automaticallyImplyLeading: true,
                title: const Text('Lessons Library'),
            ),
            body: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        Expanded(
                            child: ListView.builder(
                                itemCount: lessons.length,
                                itemBuilder: (context, index) {
                                    return ListTile(
                                        title: Text(lessons[index].lessonName),
                                    );
                                },
                            ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                            onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const HomePage(),
                                    ),
                                );
                            },
                            child: const Text('Home'),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                            onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const UploadPage(),
                                    ),
                                );
                            },
                            child: const Text('Upload Media'),
                        ),
                    ],
                ),
            ),
        );
    }
}
