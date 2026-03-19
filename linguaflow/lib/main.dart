import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:linguaflow/providers/user_provider.dart';
import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:linguaflow/providers/flashdeck_provider.dart';
import 'package:linguaflow/providers/reading_provider.dart';

import 'package:linguaflow/pages/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // wrap the material app with MultiProvider to use the UserProvider class
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => UserProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => LessonsProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => ReadingProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => FlashdeckProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const LoginPage(),
      ),
    );
  }
}

