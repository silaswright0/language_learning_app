import 'package:flutter/material.dart';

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
                            onPressed: () {
                                showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                        title: const Text("Import Downloaded Media"),
                                        content: const Text("Import your transcript or video here."),
                                        actions: [
                                            TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                child: const Text("Close"),
                                            ),
                                        ],
                                    ),
                                );
                            },
                            child: const Text("Import from device"),
                        ),

                        const SizedBox(height: 20),
                        ElevatedButton(
                            onPressed: () {
                                showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                        title: const Text("Import Web Media"),
                                        content: const Text("Insert your URL here."),
                                        actions: [
                                            TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                child: const Text("Close"),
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