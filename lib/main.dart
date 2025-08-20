// main.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated/app_localizations.dart'; // auto-generated
import 'theme/app_settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppSettingsProvider(),
      child: const ShrifalApp(),
    ),
  );


}

class ShrifalApp extends StatelessWidget {
  const ShrifalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettingsProvider>(
      builder: (context, settings, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Shrifal AI',

          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: settings.themeMode,

          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const InitialSessionLoader(),
        );
      },
    );
  }
}




class InitialSessionLoader extends StatefulWidget {
  const InitialSessionLoader({super.key});

  @override
  State<InitialSessionLoader> createState() => _InitialSessionLoaderState();
}

class _InitialSessionLoaderState extends State<InitialSessionLoader> {
  String? _sessionId;

  @override
  void initState() {
    super.initState();
    _loadOrCreateInitialSession();
  }

  Future<void> _loadOrCreateInitialSession() async {
    final collection = FirebaseFirestore.instance.collection('chat_sessions');
    final snapshot = await collection.orderBy('createdAt').get();
    for (final doc in snapshot.docs) {
      final msgs = await doc.reference.collection('messages').get();
      if (msgs.docs.isEmpty) {
        setState(() => _sessionId = doc.id);
        return;
      }
    }
    final newDoc = await collection.add({
      'title': 'New Chat',
      'createdAt': FieldValue.serverTimestamp(),
    });
    setState(() => _sessionId = newDoc.id);
  }

  @override
  Widget build(BuildContext context) {
    if (_sessionId == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return ShrifalHomeScreen(initialSession: _sessionId!);
  }
}

