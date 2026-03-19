import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/providers/user_provider.dart';

import 'package:linguaflow/pages/login_page.dart';
import 'package:linguaflow/pages/lessons_page.dart';



class HomePage extends StatelessWidget {

    const HomePage({super.key});

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                automaticallyImplyLeading: false,
                title: const Text('LinguaFlow'),
            ),
            body: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        Text(
                            context.watch<UserProvider>().username,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 25,
                            ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                            onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const LoginPage(),
                                    ),
                                );
                            },
                            child: const Text('Log out'),
                        ),
                        const SizedBox(height: 70),
                        ElevatedButton(
                            onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const LessonsPage(),
                                    ),
                                );
                            },
                            child: const Text('Lessons Library'),
                        ),
                    ],
                ),
            ),
        );
    }
}