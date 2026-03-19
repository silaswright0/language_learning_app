import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/providers/user_provider.dart';
import 'package:linguaflow/providers/flashdeck_provider.dart';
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
          create: (context) => FlashdeckProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'LinguaFlow',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        home: const LoginPage(),
      ),
    );
  }
}

