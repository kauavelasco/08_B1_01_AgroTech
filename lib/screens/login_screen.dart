import 'package:flutter/material.dart';
import '../src/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();

  bool obscurePassword = true;

  void handleLogin() async {
    bool isValid = await AuthService.login(
      emailController.text,
      senhaController.text,
    );

    if (isValid) {
      Navigator.pushReplacementNamed(context, '/manejo');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dados de acesso inválidos'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 100),
          Center(
            child: Image.asset(
              'assets/logo.png',
              width: 200,
            ),
          ),
          const SizedBox(height: 50),
          Center(
            child: Text(
              'Uma nova forma de cuidar de sua\nfazenda!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 55),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 65),
            child: TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                suffixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 65),
            child: TextField(
              controller: senhaController,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
                suffixIcon: GestureDetector(
                  onTapDown: (_) {
                    setState(() => obscurePassword = false);
                  },
                  onTapUp: (_) {
                    setState(() => obscurePassword = true);
                  },
                  child: const Icon(Icons.visibility),
                ),
              ),
            ),
          ),
          const SizedBox(height: 50),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 65),
            child: ElevatedButton(
              onPressed: handleLogin,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                foregroundColor: Colors.black,
                backgroundColor: Colors.grey.shade300,
              ),
              child: const Text('Logar'),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 65),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/cadastro-animal');
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                foregroundColor: Colors.black,
                backgroundColor: Colors.grey.shade300,
              ),
              child: const Text('Cadastre seu animal'),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}