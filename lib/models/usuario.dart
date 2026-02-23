class Usuario {
  final String nombres;
  final String email;
  final String telefono;
  final String username;
  final String password;
  final DateTime fechaRegistro;
  final bool activo;
  final String? foto; // opcional

  Usuario({
    required this.nombres,
    required this.email,
    required this.telefono,
    required this.username,
    required this.password,
    required this.fechaRegistro,
    this.activo = true,
    this.foto,
  });

  Map<String, dynamic> toMap() => {
        'nombres': nombres,
        'email': email,
        'telefono': telefono,
        'username': username,
        'password': password,
        'fechaRegistro': fechaRegistro.toIso8601String(),
        'activo': activo,
        'foto': foto,
      };

  factory Usuario.fromMap(Map<String, dynamic> map) => Usuario(
        nombres: map['nombres'],
        email: map['email'],
        telefono: map['telefono'],
        username: map['username'],
        password: map['password'],
        fechaRegistro: DateTime.parse(map['fechaRegistro']),
        activo: map['activo'],
        foto: map['foto'],
      );
}
