import 'package:agrotech/screens/cadastro_animal_screen.dart';
import 'package:flutter/material.dart';
import 'package:agrotech/screens/login_screen.dart';
import 'package:agrotech/screens/manejo_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgroTech',
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/manejo': (context) => const ManejoScreen(),
        '/cadastro-animal': (context) => CadastroAnimalScreen()
      },
    );
  }
}