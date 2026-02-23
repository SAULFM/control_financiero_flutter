import 'package:flutter/material.dart';
import '/models/movimiento.dart';

class EstadoFinancieroPage extends StatelessWidget {
  final double totalIngresos;
  final List<Movimiento> movimientos;

  const EstadoFinancieroPage({
    super.key,
    required this.totalIngresos,
    required this.movimientos,
  });

  double get necesidadesReal => movimientos
      .where((m) =>
          !m.esIngreso &&
          ['Alimentación', 'Salud', 'Servicios', 'Transporte']
              .contains(m.categoria))
      .fold(0.0, (s, m) => s + m.monto);

  double get gustosReal => movimientos
      .where((m) =>
          !m.esIngreso &&
          ['Entretenimiento', 'Compras Personales', 'Salidas']
              .contains(m.categoria))
      .fold(0.0, (s, m) => s + m.monto);

  double get ahorroReal =>
      totalIngresos - necesidadesReal - gustosReal;

  @override
  Widget build(BuildContext context) {
    final necesidadesIdeal = totalIngresos * 0.5;
    final gustosIdeal = totalIngresos * 0.3;
    final ahorroIdeal = totalIngresos * 0.2;

    int score = 0;
    if (necesidadesReal <= necesidadesIdeal) score++;
    if (gustosReal <= gustosIdeal) score++;
    if (ahorroReal >= ahorroIdeal) score++;

    late Color color;
    late String estado;
    late IconData icono;
    late String recomendacion;

    if (score == 3) {
      color = Colors.green;
      estado = 'SALUDABLE';
      icono = Icons.favorite;
      recomendacion = 'Mantén este equilibrio financiero.';
    } else if (score == 2) {
      color = Colors.orange;
      estado = 'EN RIESGO';
      icono = Icons.warning;
      recomendacion = 'Revisa tus gastos en Gustos para mejorar tu ahorro.';
    } else {
      color = Colors.red;
      estado = 'CRÍTICO';
      icono = Icons.error;
      recomendacion = 'Es necesario reducir gastos y priorizar el ahorro.';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Estado Financiero')),
      
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icono, size: 80, color: color),
            const SizedBox(height: 12),
            Text(
              estado,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            
            const SizedBox(height: 20),

            _itemEstado(
              'Necesidades',
              necesidadesReal,
              necesidadesIdeal,
            ),
            _itemEstado(
              'Gustos',
              gustosReal,
              gustosIdeal,
            ),
            _itemEstado(
              'Ahorro',
              ahorroReal,
              ahorroIdeal,
              esAhorro: true,
            ),

            const Divider(height: 30),

            _recomendacionCard(
              mensaje: recomendacion,
              score: score,
              color: color,
            ),            
          ],
        ),
      ),
    );
  }

  Widget _itemEstado(
    String titulo,
    double real,
    double ideal, {
    bool esAhorro = false,
  }) {
    final bool ok =
        esAhorro ? real >= ideal : real <= ideal;

    return ListTile(
      leading: Icon(
        ok ? Icons.check_circle : Icons.cancel,
        color: ok ? Colors.green : Colors.red,
      ),
      title: Text(titulo),
      subtitle: Text(
        'Real: S/ ${real.toStringAsFixed(2)} | Ideal: S/ ${ideal.toStringAsFixed(2)}',
      ),
    );
  }

  Widget _recomendacionCard({
    required String mensaje,
    required int score,
    required Color color,
  }) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: color,
                  size: 28,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Recomendación',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              'Evaluación: $score de 3 reglas cumplidas',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),

            const SizedBox(height: 12),

            Text(
              mensaje,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
