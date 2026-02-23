import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '/models/movimiento.dart';

class ReglaAhorroPage extends StatefulWidget {
  final double totalIngresos;
  final List<Movimiento> movimientos;

  const ReglaAhorroPage({
    super.key,
    required this.totalIngresos,
    required this.movimientos,
  });

  @override
  State<ReglaAhorroPage> createState() => _ReglaAhorroPageState();
}

enum TipoGrafico { ideal, real, comparativo }

class _ReglaAhorroPageState extends State<ReglaAhorroPage> {
  TipoGrafico graficoSeleccionado = TipoGrafico.ideal;

  double get necesidadesIdeal => widget.totalIngresos * 0.50;
  double get gustosIdeal => widget.totalIngresos * 0.30;
  double get ahorroIdeal => widget.totalIngresos * 0.20;

  double get necesidadesReal {
    return widget.movimientos
        .where(
          (m) =>
              !m.esIngreso &&
              [
                'Alimentación',
                'Salud',
                'Servicios',
                'Transporte',
              ].contains(m.categoria),
        )
        .fold(0.0, (s, m) => s + m.monto);
  }
  double get gustosReal {
    return widget.movimientos
        .where(
          (m) =>
              !m.esIngreso &&
              [
                'Entretenimiento',
                'Compras Personales',
                'Salidas',
              ].contains(m.categoria),
        )
        .fold(0.0, (s, m) => s + m.monto);
  }

  String get tituloGrafico {
    switch (graficoSeleccionado) {
      case TipoGrafico.ideal:
        return 'Distribución Ideal de Gastos';
      case TipoGrafico.real:
        return 'Distribución Real de Gastos';
      case TipoGrafico.comparativo:
        return 'Comparativo Ideal vs Real';
    }
  }

  String get subtituloGrafico {
    switch (graficoSeleccionado) {
      case TipoGrafico.ideal:
        return 'Modelo recomendado para organizar tus ingresos';
      case TipoGrafico.real:
        return 'Basado en tus movimientos registrados';
      case TipoGrafico.comparativo:
        return 'Comparación entre lo ideal y lo que realmente gastas';
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Regla de Ahorro')),
      body: widget.totalIngresos == 0
          ? const Center(
              child: Text(
                'Registra ingresos para aplicar la regla de ahorro',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tituloGrafico,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtituloGrafico,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _selectorGrafico(),
                  const SizedBox(height: 10),
                  if (graficoSeleccionado == TipoGrafico.comparativo) ...[
                    _leyendaComparativa(),
                  ],
                  // 🔵 GRÁFICO CIRCULAR
                  _graficoCircular(),

                  const SizedBox(height: 8),

                  // 🏷️ LEYENDA
                  if (graficoSeleccionado != TipoGrafico.comparativo) _leyenda(),

                  const SizedBox(height: 15),

                  // 📊 IDEAL VS REAL
                  _item(
                    titulo: 'Necesidades',
                    ideal: necesidadesIdeal,
                    real: necesidadesReal,
                    color: Colors.blue,
                  ),
                  _item(
                    titulo: 'Gustos',
                    ideal: gustosIdeal,
                    real: gustosReal,
                    color: Colors.orange,
                  ),
                  _item(
                    titulo: 'Ahorro',
                    ideal: ahorroIdeal,
                    real: widget.totalIngresos - necesidadesReal - gustosReal,
                    color: Colors.green,
                    esAhorro: true,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _item({
    required String titulo,
    required double ideal,
    required double real,
    required Color color,
    bool esAhorro = false,
  }) {

    String mensaje;
    Color mensajeColor;
    IconData icono;

    if (esAhorro) {
      if (real >= ideal) {
        mensaje = 'Excelente ahorro 💚';
        mensajeColor = Colors.green;
        icono = Icons.trending_up;
      } else {
        mensaje = 'Te falta ahorrar S/ ${(ideal - real).toStringAsFixed(2)}';
        mensajeColor = Colors.orange;
        icono = Icons.savings;
      }
    } else {
      if (real <= ideal) {
        mensaje = 'Vas bien 👍';
        mensajeColor = Colors.green;
        icono = Icons.check_circle;
      } else {
        mensaje = 'Exceso: S/ ${(real - ideal).toStringAsFixed(2)}';
        mensajeColor = Colors.red;
        icono = Icons.warning;
      }
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icono, color: mensajeColor),
        ),
        title: Text(titulo),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ideal: S/ ${ideal.toStringAsFixed(2)}'),
            Text('Real:  S/ ${real.toStringAsFixed(2)}'),
            Text(
              mensaje,
              style: TextStyle(
                color: mensajeColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectorGrafico() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      children: [
        ChoiceChip(
          label: const Text('Ideal'),
          selected: graficoSeleccionado == TipoGrafico.ideal,
          onSelected: (_) {
            setState(() {
              graficoSeleccionado = TipoGrafico.ideal;
            });
          },
        ),
        ChoiceChip(
          label: const Text('Real'),
          selected: graficoSeleccionado == TipoGrafico.real,
          onSelected: (_) {
            setState(() {
              graficoSeleccionado = TipoGrafico.real;
            });
          },
        ),
        ChoiceChip(
          label: const Text('Comparativo'),
          selected: graficoSeleccionado == TipoGrafico.comparativo,
          onSelected: (_) {
            setState(() {
              graficoSeleccionado = TipoGrafico.comparativo;
            });
          },
        ),
      ],
    );
  }

  Widget _graficoCircular() {
    switch (graficoSeleccionado) {
      case TipoGrafico.ideal:
      case TipoGrafico.real:
        return _graficoReglaDeAhorro(); // tu pie actual
      case TipoGrafico.comparativo:
        return _graficoComparativo();   // barras
    }
  }

  Widget _graficoComparativo() {
    final double maxValor = [
      necesidadesIdeal,
      gustosIdeal,
      ahorroIdeal,
      necesidadesReal,
      gustosReal,
      widget.totalIngresos - necesidadesReal - gustosReal,
    ].reduce((a, b) => a > b ? a : b);

    final double maxY = maxValor * 1.2; // aire visual arriba

    return SizedBox(
      height: 240,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(enabled: true),
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),

          titlesData: FlTitlesData(
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

            // 👈 EJE Y ARREGLADO
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42, // CLAVE
                interval: maxY / 4,
                getTitlesWidget: (value, _) {
                  return Text(
                    'S/ ${value.toInt()}',
                    style: const TextStyle(fontSize: 11),
                  );
                },
              ),
            ),

            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  switch (value.toInt()) {
                    case 0:
                      return const Text('Necesidades');
                    case 1:
                      return const Text('Gustos');
                    case 2:
                      return const Text('Ahorro');
                    default:
                      return const SizedBox.shrink();
                  }
                },
              ),
            ),
          ),

          barGroups: [
            _grupoBarra(0, necesidadesIdeal, necesidadesReal),
            _grupoBarra(1, gustosIdeal, gustosReal),
            _grupoBarra(
              2,
              ahorroIdeal,
              widget.totalIngresos - necesidadesReal - gustosReal,
            ),
          ],
        ),
),
    );
  }

  BarChartGroupData _grupoBarra(
    int x,
    double ideal,
    double real,
  ) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: ideal,
          width: 12,
          color: Colors.grey.shade400,
          borderRadius: BorderRadius.circular(4),
        ),
        BarChartRodData(
          toY: real,
          width: 14,
          color: Colors.blue,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
      barsSpace: 6,
    );
  }

  Widget _graficoReglaDeAhorro() {
    final bool esIdeal = graficoSeleccionado == TipoGrafico.ideal;

    final double necesidades = 
      esIdeal ? necesidadesIdeal : necesidadesReal;
    final double gustos = 
      esIdeal ? gustosIdeal : gustosReal;
    final double ahorro = 
      esIdeal ? ahorroIdeal : widget.totalIngresos - necesidadesReal - gustosReal;

    final double total = necesidades + gustos + ahorro;

    if (total <= 0) {
      return const Center(
        child: Text(
          'No hay datos suficientes para mostrar el gráfico',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 45,
          sections: [
            _section(
              valor: necesidades,
              total: total,
              color: Colors.blue,
            ),
            _section(
              valor: gustos,
              total: total,
              color: Colors.orange,
            ),
            _section(
              valor: ahorro,
              total: total,
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  PieChartSectionData _section({
    required double valor,
    required double total,
    required Color color,
  }) {
    final porcentaje = (valor / total) * 100;

    return PieChartSectionData(
      value: porcentaje,
      color: color,
      radius: 60,
      title: '${porcentaje.toStringAsFixed(0)}%',
      titleStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _leyenda() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: const [
        _ItemLeyenda(color: Colors.blue, texto: 'Necesidades ', icono: Icons.home,),
        _ItemLeyenda(color: Colors.orange, texto: 'Gustos', icono: Icons.local_cafe,),
        _ItemLeyenda(color: Colors.green, texto: 'Ahorro', icono: Icons.savings,),
      ],
    );
  }
}
  Widget _leyendaComparativa() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _itemLeyendaBarra(
          color: Colors.grey.shade400,
          texto: 'Ideal',
        ),
        const SizedBox(width: 20),
        _itemLeyendaBarra(
          color: Colors.blue,
          texto: 'Real',
        ),
      ],
    );
  }

  Widget _itemLeyendaBarra({
    required Color color,
    required String texto,
  }) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          texto,
          style: const TextStyle(fontSize: 13),
        ),
      ],
    );
  }

class _ItemLeyenda extends StatelessWidget {
  final Color color;
  final String texto;
  final IconData icono;

  const _ItemLeyenda({
    required this.color,
    required this.texto,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, color: color, size: 18),          
          const SizedBox(width: 6),
          Text(texto),
        ],
      ),
    );
  }
}





