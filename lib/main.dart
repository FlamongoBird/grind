import 'package:flutter/material.dart';
import 'package:grind/routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:grind/services/models.dart';
import 'package:grind/services/firestore.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamProvider(
      create: (_) => FirestoreService().streamUser(),
      initialData: UserData(),
      child: MaterialApp(
        routes: appRoutes,
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
      ),
    );
  }
}
