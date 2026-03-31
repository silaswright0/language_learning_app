import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:linguaflow/pages/home_page.dart';
import 'package:linguaflow/pages/login_page.dart';
import 'package:linguaflow/providers/flashdeck_provider.dart';
import 'package:linguaflow/providers/lessons_provider.dart';
import 'package:linguaflow/providers/reading_provider.dart';
import 'package:linguaflow/providers/user_provider.dart';
import 'package:linguaflow/services/supabase_backend.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppBootstrap());
}

class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key, this.backendFutureOverride});

  final Future<SupabaseBackend>? backendFutureOverride;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late final Future<SupabaseBackend> _backendFuture;

  @override
  void initState() {
    super.initState();
    _backendFuture = widget.backendFutureOverride ?? SupabaseBackend.createFromEnv();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SupabaseBackend>(
      future: _backendFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return MaterialApp(
            home: Scaffold(
              body: Center(
                child: snapshot.hasError
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          snapshot.error.toString(),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
          );
        }

        return LinguaFlowApp(backend: snapshot.data!);
      },
    );
  }
}

class LinguaFlowApp extends StatelessWidget {
  const LinguaFlowApp({super.key, required this.backend});

  final SupabaseBackend backend;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => UserProvider(backend)..initialize(),
        ),
        ChangeNotifierProxyProvider<UserProvider, LessonsProvider>(
          create: (context) => LessonsProvider(backend),
          update: (context, userProvider, lessonsProvider) {
            lessonsProvider!.setActiveUser(userProvider.activeUserId);
            return lessonsProvider;
          },
        ),
        ChangeNotifierProxyProvider<UserProvider, ReadingProvider>(
          create: (context) => ReadingProvider(backend),
          update: (context, userProvider, readingProvider) {
            readingProvider!.setActiveUser(userProvider.activeUserId);
            return readingProvider;
          },
        ),
        ChangeNotifierProxyProvider<UserProvider, FlashdeckProvider>(
          create: (context) => FlashdeckProvider(backend),
          update: (context, userProvider, flashdeckProvider) {
            flashdeckProvider!.setActiveUser(userProvider.activeUserId);
            return flashdeckProvider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'LinguaFlow',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: Consumer<UserProvider>(
          builder: (context, userProvider, child) {
            if (!userProvider.initialized) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            return userProvider.isAuthenticated
                ? const HomePage()
                : const LoginPage();
          },
        ),
      ),
    );
  }
}
