import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart'; // tu HomePage actual
import 'register_page.dart'; // luego la creamos

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usuarioController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool cargando = false;

  Future<void> login() async {
    final prefs = await SharedPreferences.getInstance();

    final usuariosJson = prefs.getString('usuarios');

    if (usuariosJson == null) {
      _mostrarError('No hay usuarios registrados');
      return;
    }

    final List usuarios = jsonDecode(usuariosJson);

    final usuario = usuarios.firstWhere(
      (u) =>
          u['username'] == usuarioController.text &&
          u['password'] == passwordController.text,
      orElse: () => null,
    );

    if (usuario == null) {
      _mostrarError('Usuario o contraseña incorrectos');
      return;
    }

    
    await prefs.setBool('logueado', true); // Guardar Sesión
    await prefs.setString('usuario_logueado', usuario['username']); // Guardar usuario completo logueado

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.account_circle, size: 90, color: Colors.blue),
              const SizedBox(height: 20),

              const Text(
                'Control Financiero',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 40),

              TextField(
                controller: usuarioController,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  prefixIcon: Icon(Icons.person),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: Icon(Icons.lock),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: cargando ? null : login,
                  child: const Text('Iniciar sesión'),
                ),
              ),

              const SizedBox(height: 15),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterPage()),
                  );
                },
                child: const Text('Crear una cuenta'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    usuarioController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
