import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:music_diary/repositories/music_repository.dart';
import 'package:music_diary/screens/login_screen.dart';
import 'package:music_diary/services/analytics_service.dart';
import 'package:music_diary/constants/app_strings.dart';
import 'firebase_options.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:music_diary/blocs/music_list/music_list_bloc.dart';
import 'package:music_diary/screens/home_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  await SentryFlutter.init(
    (options) {
      options.dsn =
          'https://36e83d5d8e52eb9eb68d582a7b872733@o4510318252916736.ingest.de.sentry.io/4510318256062544';
      options.tracesSampleRate = 1.0;
      options.profilesSampleRate = 1.0;
      options.debug = true;
    },
    appRunner: () async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      runApp(MyApp(analyticsService: AnalyticsService()));
    },
  );
}

class MyApp extends StatelessWidget {
  final AnalyticsService analyticsService;

  const MyApp({super.key, required this.analyticsService});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => FirestoreMusicRepository(),
      child: BlocProvider(
        create: (context) => MusicListBloc(
          musicRepository: context.read<FirestoreMusicRepository>(),
        ),
        child: MaterialApp(
          title: AppStrings.appTitle,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: Colors.white,
          ),
          navigatorObservers: [analyticsService.getAnalyticsObserver()],
          home: const AuthWrapper(),
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
