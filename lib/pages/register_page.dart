import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController nombresController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController numeroController = TextEditingController();
  final TextEditingController usuarioController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> registrarUsuario() async {
    if (nombresController.text.isEmpty ||
        emailController.text.isEmpty ||
        numeroController.text.isEmpty ||
        usuarioController.text.isEmpty ||
        passwordController.text.isEmpty) {
      _mostrarError('Completa todos los campos');
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    // 1️⃣ Obtener lista de usuarios
    final usuariosJson = prefs.getString('usuarios');
    List usuarios = usuariosJson != null ? jsonDecode(usuariosJson) : [];

    // 2️⃣ Validar username único
    final existe = usuarios.any(
      (u) => u['username'] == usuarioController.text,
    );

    if (existe) {
      _mostrarError('El usuario ya existe');
      return;
    }

    // 3️⃣ Crear nuevo usuario
    final nuevoUsuario = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'foto': null,
      'nombres': nombresController.text,
      'email': emailController.text,
      'numero': numeroController.text,
      'username': usuarioController.text,
      'password': passwordController.text,
    };

    // 4️⃣ Agregar a la lista
    usuarios.add(nuevoUsuario);

    // 5️⃣ Guardar lista actualizada
    await prefs.setString('usuarios', jsonEncode(usuarios));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cuenta creada correctamente')),
    );

    Navigator.pop(context);
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.person_add, size: 80, color: Colors.blue),
            const SizedBox(height: 30),

            TextField(
              controller: nombresController,
              decoration: const InputDecoration(
                labelText: 'Nombres completos',
                prefixIcon: Icon(Icons.badge),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: numeroController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Número',
                prefixIcon: Icon(Icons.phone),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: usuarioController,
              decoration: const InputDecoration(
                labelText: 'Usuario',
                prefixIcon: Icon(Icons.person),
              ),
            ),

            const SizedBox(height: 15),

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
                onPressed: registrarUsuario,
                child: const Text('Registrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    nombresController.dispose();
    emailController.dispose();
    numeroController.dispose();
    usuarioController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
