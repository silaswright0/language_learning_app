import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:linguaflow/providers/user_provider.dart';
import 'package:linguaflow/pages/home_page.dart';


class LoginPage extends StatelessWidget {

    const LoginPage({super.key});

    // login screen
    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                automaticallyImplyLeading: false,
                title: const Text('Login'),
            ),
            // TODO: add textfields and call read with userprovider's updater methods
            body: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        ElevatedButton(
                            onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => const HomePage(),
                                    ),
                                );
                            },
                            child: const Text('Log in'),
                        ),
                    ],
                ),
            ),
        );
    }

}