import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConfiguracionPage extends StatefulWidget {
  const ConfiguracionPage({super.key});

@override
  State<ConfiguracionPage> createState() => _ConfiguracionPageState();
}

Map<String,int> regla ={
  "necesidades":50,
  "gustos": 30,
  "ahorro":20
}
clave: regla_ahorro
valor: json

{
  necesidades: 50,
  gustos: 30,
  ahorro: 20
}

class _ConfiguracionPageState extends State<ConfiguracionPage> {
  Map<String, dynamic>? usuario;

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    final prefs = await SharedPreferences.getInstance();

    final username = prefs.getString('usuario_logueado');
    final usuariosJson = prefs.getString('usuarios');

    if (username == null || usuariosJson == null) return;

    final List usuarios = jsonDecode(usuariosJson);

    final user = usuarios.firstWhere(
      (u) => u['username'] == username,
      orElse: () => null,
    );

    final reglaJson = prefs.getString('regla_ahorro');

    if(reglaJson != null) {
      regla = Map<String,int>.from(jsonDecode(reglaJson));
    }

    if (user != null) {
      setState(() {
        usuario = user;
      });
    }
  }

  Future<void> _cambiarRegla() async {
  final prefs = await SharedPreferences.getInstance();

  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Elegir regla de ahorro",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            ListTile(
              title: const Text("50 / 30 / 20"),
              subtitle: const Text("Equilibrada (recomendada)"),
              onTap: () async {
                regla = {"necesidades": 50, "gustos": 30, "ahorro": 20};
                await prefs.setString('regla_ahorro', jsonEncode(regla));
                setState(() {});
                Navigator.pop(context);
              },
            ),

            ListTile(
              title: const Text("60 / 30 / 10"),
              subtitle: const Text("Más gasto diario"),
              onTap: () async {
                regla = {"necesidades": 60, "gustos": 30, "ahorro": 10};
                await prefs.setString('regla_ahorro', jsonEncode(regla));
                setState(() {});
                Navigator.pop(context);
              },
            ),

            ListTile(
              title: const Text("Personalizada"),
              subtitle: const Text("Define tus porcentajes"),
              onTap: () {
                Navigator.pop(context);
                _reglaPersonalizada();
              },
            ),
          ],
        ),
      );
    },
  );
}

  void _reglaPersonalizada() {
  final nCtrl = TextEditingController();
  final gCtrl = TextEditingController();
  final aCtrl = TextEditingController();

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Regla personalizada"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: nCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Necesidades %")),
          TextField(controller: gCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Gustos %")),
          TextField(controller: aCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Ahorro %")),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
        ElevatedButton(
          child: const Text("Guardar"),
          onPressed: () async {
            final n = int.tryParse(nCtrl.text) ?? 0;
            final g = int.tryParse(gCtrl.text) ?? 0;
            final a = int.tryParse(aCtrl.text) ?? 0;

            if (n + g + a != 100) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("La suma debe ser 100%")),
              );
              return;
            }

            final prefs = await SharedPreferences.getInstance();
            regla = {"necesidades": n, "gustos": g, "ahorro": a};
            await prefs.setString('regla_ahorro', jsonEncode(regla));

            setState(() {});
            Navigator.pop(context);
          },
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración'), centerTitle: true),
      body: usuario == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ================= PERFIL =================
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 35,
                    child: Icon(Icons.person, size: 40),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    usuario?['nombres'] ?? '',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    usuario?['email'] ?? '',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '📞 ${usuario?['numero'] ?? ''}',
                    style: const TextStyle(color: Colors.grey),
                  ),                  
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit),
                    label: const Text('Editar perfil'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ================= REGLA DE AHORRO =================
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.balance),
                      SizedBox(width: 8),
                      Text(
                        'Regla de ahorro',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text('Actual:'),
                  const SizedBox(height: 6),
                  Text('• ${regla["necesidades"]}% Necesidades'),
                  Text('• ${regla["gustos"]}% Gustos'),
                  Text('• ${regla["ahorro"]}% Ahorro'),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _cambiarRegla,
                      icon: const Icon(Icons.settings),
                      label: const Text('Cambiar regla'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ================= NOTIFICACIONES =================
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: const [
                SwitchListTile(
                  title: Text('Aviso por gasto excesivo'),
                  value: true,
                  onChanged: null,
                ),
                Divider(height: 1),
                SwitchListTile(
                  title: Text('Aviso cuando no hay ahorro'),
                  value: false,
                  onChanged: null,
                ),
                Divider(height: 1),
                SwitchListTile(
                  title: Text('Recordar registrar movimientos'),
                  value: true,
                  onChanged: null,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ================= APLICACIÓN =================
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.attach_money),
                  title: Text('Moneda'),
                  trailing: Text('S/'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Versión'),
                  trailing: Text('1.0.0'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.description),
                  title: Text('Términos y condiciones'),
                  trailing: Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ================= CERRAR SESIÓN =================
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Cerrar sesión',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}
