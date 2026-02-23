class Movimiento {
  final bool esIngreso;
  final double monto;
  final String nota;
  final String metodoPago;
  final String? categoria;
  final String? tipoIngreso;
  final DateTime fecha;

  Movimiento({
    required this.esIngreso,
    required this.monto,
    required this.nota,
    required this.metodoPago,
    this.categoria,
    this.tipoIngreso,
    required this.fecha,
  });

  Map<String, dynamic> toMap() => {
        'esIngreso': esIngreso,
        'monto': monto,
        'nota': nota,
        'metodoPago': metodoPago,
        'categoria': categoria,
        'tipoIngreso': tipoIngreso,
        'fecha': fecha.toIso8601String(),
      };

  factory Movimiento.fromMap(Map<String, dynamic> map) => Movimiento(
        esIngreso: map['esIngreso'],
        monto: map['monto'],
        nota: map['nota'],
        metodoPago: map['metodoPago'],
        categoria: map['categoria'],
        tipoIngreso: map['tipoIngreso'],
        fecha: DateTime.parse(map['fecha']),
      );
}
