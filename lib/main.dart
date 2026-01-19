import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistema Electoral Pro',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      // Definimos rutas para poder regresar al login fácilmente
      initialRoute: '/',
      routes: {'/': (context) => const LoginScreen()},
    );
  }
}
