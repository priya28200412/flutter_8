import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'water_search.dart';
import 'firebase_options.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Run the app immediately. Initialize Firebase in the background so
  // the UI appears even if Firebase isn't configured for the current
  // platform (e.g. web) yet.
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? _initError;

  @override
  void initState() {
    super.initState();
    _initFirebase();
  }

  Future<void> _initFirebase() async {
    try {
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } on UnsupportedError catch (e) {
        // Placeholder firebase_options.dart throws UnsupportedError; surface
        // the message to the user so they know to run `flutterfire configure`.
        setState(() {
          _initError = e.message;
        });
        return;
      }
    } catch (e) {
      // Keep the UI running even if Firebase init fails. Record the
      // error so we can show a non-blocking banner to the user.
      setState(() {
        _initError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Water Intake Reminder',
      home: Stack(
        children: [
          const WaterSearchPage(),
          if (_initError != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                child: SafeArea(
                  bottom: false,
                  child: Text(
                    'Firebase init failed: $_initError',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
