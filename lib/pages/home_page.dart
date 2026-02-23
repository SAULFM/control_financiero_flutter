import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'regla_ahorro_page.dart';
import 'estado_financiero_page.dart';
import 'package:control_financiero/models/movimiento.dart';
import 'configuracion_page.dart';

enum MenuOption { inicio, graficos, movimientos, ahorro }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

String nombreUsuario = '';
String emailUsuario = '';

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    cargarUsuario();
    cargarDatosLocales();
  }

  Future<void> cargarUsuario() async {
    final prefs = await SharedPreferences.getInstance();

    final username = prefs.getString('usuario_logueado');
    final usuariosJson = prefs.getString('usuarios');

    if (username == null || usuariosJson == null) return;

    final List usuarios = jsonDecode(usuariosJson);

    final usuario = usuarios.firstWhere((u) => u['username'] == username);

    setState(() {
      nombreUsuario = usuario['nombres'];
      emailUsuario = usuario['email'];
    });
  }

  MenuOption opcionSeleccionada = MenuOption.inicio;

  Drawer buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(nombreUsuario),
            accountEmail: Text(emailUsuario),
            currentAccountPicture: const CircleAvatar(
              child: Icon(Icons.person, size: 40),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Inicio'),
            onTap: () {
              setState(() {
                opcionSeleccionada = MenuOption.inicio;
              });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('Movimientos'),
            onTap: () {
              setState(() {
                opcionSeleccionada = MenuOption.movimientos;
              });
              Navigator.pop(context);
            },
          ),

          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Gráficos'),
            onTap: () {
              setState(() {
                opcionSeleccionada = MenuOption.graficos;
              });
              Navigator.pop(context);
            },
          ),


          ListTile(
            leading: const Icon(Icons.savings),
            title: const Text('Regla de ahorro'),
            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReglaAhorroPage(
                    totalIngresos: totalIngresos,
                    movimientos: movimientos,
                  ),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.health_and_safety),
            title: const Text('Estado Financiero'),
            subtitle: const Text('Diagnóstico y recomendaciones'),
            onTap: () {
              Navigator.pop(context); // cerrar drawer
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EstadoFinancieroPage(
                    totalIngresos: totalIngresos,
                    movimientos: movimientos,
                  ),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración'),
            subtitle: const Text('Preferencias y ajustes'),
            onTap: () {
              Navigator.pop(context); // cerrar drawer
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ConfiguracionPage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // 💰 SALDO
  double saldo = 0.0;

  // FECHAS - FILTRO
  DateTime? fechaDesde;
  DateTime? fechaHasta;
  String filtroTipo = 'todos'; // todos | ingresos | gastos

  // LISTAR MOVIMIENTOS (I/G)
  List<Movimiento> movimientos = [];

  // LISTAR MOVIMIENTOS FILTRADOS (I/G)
  List<Movimiento> get movimientosFiltrados {
    if (fechaDesde == null && fechaHasta == null) {
      return movimientos;
    }

    return movimientos.where((mov) {
      final fecha = mov.fecha;

      if (fechaDesde != null && fecha.isBefore(fechaDesde!)) {
        return false;
      }

      if (fechaHasta != null &&
          fecha.isAfter(fechaHasta!.add(const Duration(days: 1)))) {
        return false;
      }

      return true;
    }).toList();
  }

  List<Movimiento> get movimientosPorTipo {
    switch (filtroTipo) {
      case 'ingresos':
        return movimientosFiltrados.where((m) => m.esIngreso).toList();
      case 'gastos':
        return movimientosFiltrados.where((m) => !m.esIngreso).toList();
      default:
        return movimientosFiltrados;
    }
  }

  // 🧾 CONTROLADORES
  final TextEditingController montoController = TextEditingController();
  final TextEditingController notaController = TextEditingController();

  // 🔽 VALORES SELECCIONADOS
  String? categoriaSeleccionada;
  String? metodoPagoSeleccionado;
  String? tipoIngresoSeleccionado;

  // 📋 LISTAS
  final List<String> categoriasGasto = [
    'Alimentación',
    'Compras Personales',
    'Entretenimiento',
    'Salidas',
    'Salud',
    'Servicios',
    'Transporte',
  ];

  final List<String> metodosPago = [
    'Efectivo',
    'Tarjeta Débito',
    'Tarjeta Crédito',
    'Yape',
    'Plin',
    'Agora',
    'Tunki',
  ];

  final List<String> tiposIngreso = [
    'Sueldo',
    'Honorarios',
    'Freelance',
    'Venta',
    'Préstamo',
    'Crédito',
    'Servicio',
  ];

  double get totalIngresos {
    return movimientos
        .where((m) => m.esIngreso)
        .fold(0.0, (sum, m) => sum + m.monto);
  }

  double get totalGastos {
    return movimientos
        .where((m) => !m.esIngreso)
        .fold(0.0, (sum, m) => sum + m.monto);
  }

  Map<String, double> get gastosPorCategoria {
    final Map<String, double> data = {};

    for (var mov in movimientos) {
      if (!mov.esIngreso && mov.categoria != null) {
        data[mov.categoria!] = (data[mov.categoria!] ?? 0) + mov.monto;
      }
    }

    return data;
  }

  double get ahorroIdeal => totalIngresos * 0.20;
  double get necesidadesIdeal => totalIngresos * 0.50;
  double get gustosIdeal => totalIngresos * 0.30;

  // ================= FORMULARIO =================
  void mostrarFormulario({required bool esIngreso}) {
    showDialog(
      context: context,
      barrierDismissible: false, // obliga a Cancelar o Guardar
      builder: (context) {
        return AlertDialog(
          title: Text(esIngreso ? 'Nuevo Ingreso' : 'Nuevo Gasto'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                // MONTO
                TextField(
                  controller: montoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Monto'),
                ),

                // NOTA
                TextField(
                  controller: notaController,
                  decoration: const InputDecoration(
                    labelText: 'Nota',
                    helperText:
                        'Esto permitirá conocer el motivo del movimiento realizado',
                  ),
                ),

                const SizedBox(height: 10),

                // MÉTODO DE PAGO
                DropdownButtonFormField<String>(
                  value: metodoPagoSeleccionado,
                  hint: const Text('Método de pago'),
                  items: metodosPago.map((metodo) {
                    return DropdownMenuItem(value: metodo, child: Text(metodo));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      metodoPagoSeleccionado = value;
                    });
                  },
                ),

                const SizedBox(height: 10),

                // CATEGORÍA (SOLO GASTO)
                if (!esIngreso)
                  DropdownButtonFormField<String>(
                    value: categoriaSeleccionada,
                    hint: const Text('Categoría de gasto'),
                    items: categoriasGasto.map((categoria) {
                      return DropdownMenuItem(
                        value: categoria,
                        child: Text(categoria),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        categoriaSeleccionada = value;
                      });
                    },
                  ),

                // TIPO INGRESO (SOLO INGRESO)
                if (esIngreso)
                  DropdownButtonFormField<String>(
                    value: tipoIngresoSeleccionado,
                    hint: const Text('Tipo de ingreso'),
                    items: tiposIngreso.map((tipo) {
                      return DropdownMenuItem(value: tipo, child: Text(tipo));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        tipoIngresoSeleccionado = value;
                      });
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                limpiarFormulario();
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                guardarMovimiento(esIngreso);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void mostrarFormularioEditar(Movimiento mov, int index) {
    montoController.text = mov.monto.toString();
    notaController.text = mov.nota;
    metodoPagoSeleccionado = mov.metodoPago;
    categoriaSeleccionada = mov.categoria;
    tipoIngresoSeleccionado = mov.tipoIngreso;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Editar movimiento'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: montoController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Monto'),
                ),
                TextField(
                  controller: notaController,
                  decoration: const InputDecoration(labelText: 'Nota'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                limpiarFormulario();
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                actualizarMovimiento(mov, index);
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        );
      },
    );
  }

  // ================= GUARDAR =================
  void guardarMovimiento(bool esIngreso) {
    final monto = double.tryParse(montoController.text);

    if (monto == null || monto <= 0) {
      mostrarError('Ingrese un monto válido y positivo');
      return;
    }

    if (!esIngreso && monto > saldo) {
      mostrarError('El gasto no puede ser mayor que el saldo');
      return;
    }

    if (notaController.text.trim().isEmpty) {
      mostrarError('Ingrese una nota del movimiento');
      return;
    }

    if (metodoPagoSeleccionado == null) {
      mostrarError('Seleccione un método de pago');
      return;
    }

    if (!esIngreso && categoriaSeleccionada == null) {
      mostrarError('Seleccione una categoría de gasto');
      return;
    }

    if (esIngreso && tipoIngresoSeleccionado == null) {
      mostrarError('Seleccione un tipo de ingreso');
      return;
    }

    setState(() {
      saldo = esIngreso ? saldo + monto : saldo - monto;

      movimientos.insert(
        0,
        Movimiento(
          esIngreso: esIngreso,
          monto: monto,
          nota: notaController.text,
          metodoPago: metodoPagoSeleccionado!,
          categoria: esIngreso ? null : categoriaSeleccionada,
          tipoIngreso: esIngreso ? tipoIngresoSeleccionado : null,
          fecha: DateTime.now(),
        ),
      );
    });

    guardarDatosLocales();
    limpiarFormulario();
    Navigator.pop(context);
  }

  Future<void> guardarDatosLocales() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('usuario_logueado');

    if (user == null) return;

    // Guardar saldo
    await prefs.setDouble('saldo_$user', saldo);

    // Guardar movimientos como JSON
    final movimientosJson = movimientos
        .map((m) => jsonEncode(m.toMap()))
        .toList();

    await prefs.setStringList('movimientos_$user', movimientosJson);
  }

  Future<void> cargarDatosLocales() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('usuario_logueado');

    if (user == null) return;

    final saldoGuardado = prefs.getDouble('saldo_$user');
    final movimientosJson = prefs.getStringList('movimientos_$user');

    setState(() {
      saldo = saldoGuardado ?? 0.0;
      movimientos = movimientosJson != null
          ? movimientosJson
                .map((m) => Movimiento.fromMap(jsonDecode(m)))
                .toList()
          : [];
    });
  }

  // ================= EDITAR =================
  bool puedeEditarMovimiento(Movimiento mov) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(mov.fecha).inDays;
    return diferencia <= 3;
  }

  void actualizarMovimiento(Movimiento movOriginal, int index) {
    final nuevoMonto = double.tryParse(montoController.text);

    if (nuevoMonto == null || nuevoMonto <= 0) {
      mostrarError('Monto inválido');
      return;
    }

    if (notaController.text.trim().isEmpty) {
      mostrarError('La nota no puede estar vacía');
      return;
    }

    if (metodoPagoSeleccionado == null) {
      mostrarError('Seleccione un método de pago');
      return;
    }

    // Validar saldo si es gasto
    if (!movOriginal.esIngreso) {
      final saldoTemporal = saldo + movOriginal.monto - nuevoMonto;

      if (saldoTemporal < 0) {
        mostrarError('El gasto no puede superar el saldo disponible');
        return;
      }
    }

    setState(() {
      // Quitamos el efecto anterior
      saldo = movOriginal.esIngreso
          ? saldo - movOriginal.monto
          : saldo + movOriginal.monto;

      // Aplicamos el nuevo efecto
      saldo = movOriginal.esIngreso ? saldo + nuevoMonto : saldo - nuevoMonto;

      movimientos[index] = Movimiento(
        esIngreso: movOriginal.esIngreso,
        monto: nuevoMonto,
        nota: notaController.text,
        metodoPago: metodoPagoSeleccionado!,
        categoria: movOriginal.categoria,
        tipoIngreso: movOriginal.tipoIngreso,
        fecha: movOriginal.fecha, // NO cambia
      );
    });

    guardarDatosLocales();
    limpiarFormulario();
    Navigator.pop(context);
  }

  void confirmarEdicion(Movimiento mov, int index) {
    if (!puedeEditarMovimiento(mov)) {
      mostrarError(
        'Solo se puede editar un movimiento hasta 3 días después de su registro',
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar movimiento'),
        content: const Text(
          '¿Deseas editar este movimiento?\n'
          'Recuerda que solo se permite editar hasta 3 días después.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              mostrarFormularioEditar(mov, index);
            },
            child: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  // ================= ELIMINAR =================
  void eliminarMovimiento(Movimiento mov, int index) {
    setState(() {
      // Revertir impacto en saldo
      saldo = mov.esIngreso ? saldo - mov.monto : saldo + mov.monto;

      movimientos.removeAt(index);
    });

    guardarDatosLocales();
  }

  void confirmarEliminacion(Movimiento mov, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar movimiento'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar este movimiento?\nEsta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              eliminarMovimiento(mov, index);
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  // ================= UTILIDADES =================
  void mostrarError(String mensaje) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('⚠️ $mensaje')));
  }

  Future<void> seleccionarFecha({required bool esDesde}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (esDesde) {
          fechaDesde = picked;
        } else {
          fechaHasta = picked;
        }
      });
    }
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logueado', false);
    await prefs.remove('usuario_logueado');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
  }

  void limpiarFormulario() {
    montoController.clear();
    notaController.clear();
    categoriaSeleccionada = null;
    metodoPagoSeleccionado = null;
    tipoIngresoSeleccionado = null;
  }

  // ================= UI PRINCIPAL =================
  Widget buildContenido() {
    switch (opcionSeleccionada) {
      case MenuOption.movimientos:
        return buildMovimientos();

      case MenuOption.graficos:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'Resumen financiero',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),
              buildGraficoIngresosVsGastos(),

              const SizedBox(height: 15),
              buildGraficoGastosPorCategoria(),
            ],
          ),
        );

      case MenuOption.inicio:
      default:
        return buildInicio();
    }
  }

  Widget buildInicio() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Saldo actual', style: TextStyle(fontSize: 22)),
          const SizedBox(height: 10),
          Text(
            'S/ ${saldo.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: saldo >= 0 ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 140,
                height: 45,
                child: ElevatedButton(
                  onPressed: () => mostrarFormulario(esIngreso: true),
                  child: const Text('➕ Ingreso'),
                ),
              ),
              const SizedBox(width: 20),
              SizedBox(
                width: 140,
                height: 45,
                child: ElevatedButton(
                  onPressed: () => mostrarFormulario(esIngreso: false),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('➖ Gasto'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => seleccionarFecha(esDesde: true),
                icon: const Icon(Icons.date_range),
                label: Text(
                  fechaDesde == null
                      ? 'Desde'
                      : '${fechaDesde!.day}/${fechaDesde!.month}/${fechaDesde!.year}',
                ),
              ),
              TextButton.icon(
                onPressed: () => seleccionarFecha(esDesde: false),
                icon: const Icon(Icons.date_range),
                label: Text(
                  fechaHasta == null
                      ? 'Hasta'
                      : '${fechaHasta!.day}/${fechaHasta!.month}/${fechaHasta!.year}',
                ),
              ),
              IconButton(
                tooltip: 'Limpiar filtro',
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() {
                    fechaDesde = null;
                    fechaHasta = null;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text(
            'Historial',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          Expanded(
            child: movimientosFiltrados.isEmpty
                ? const Center(
                    child: Text('No hay movimientos para este filtro'),
                  )
                : ListView.builder(
                    itemCount: movimientosFiltrados.length,
                    itemBuilder: (context, index) {
                      final mov = movimientosFiltrados[index];

                      return Card(
                        child: ListTile(
                          leading: Icon(
                            mov.esIngreso
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: mov.esIngreso ? Colors.green : Colors.red,
                          ),
                          title: Text(
                            '${mov.esIngreso ? '+' : '-'} S/ ${mov.monto.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: mov.esIngreso ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${mov.nota}\n'
                            '${mov.metodoPago}\n'
                            '📅 ${mov.fecha.day.toString().padLeft(2, '0')}/'
                            '${mov.fecha.month.toString().padLeft(2, '0')}/'
                            '${mov.fecha.year} '
                            '${mov.fecha.hour.toString().padLeft(2, '0')}:'
                            '${mov.fecha.minute.toString().padLeft(2, '0')}',
                          ),
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            onSelected: (value) {
                              if (value == 'edit') {
                                if (!puedeEditarMovimiento(mov)) {
                                  mostrarError(
                                    'Este movimiento solo puede editarse hasta 3 días después de su registro',
                                  );
                                  return;
                                }
                                confirmarEdicion(mov, index);
                              } else if (value == 'delete') {
                                confirmarEliminacion(mov, index);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                enabled: puedeEditarMovimiento(
                                  mov,
                                ), // 👈 AQUÍ ESTÁ LA CLAVE
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.edit,
                                      size: 18,
                                      color: puedeEditarMovimiento(mov)
                                          ? Colors.black
                                          : Colors.grey,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Editar',
                                      style: TextStyle(
                                        color: puedeEditarMovimiento(mov)
                                            ? Colors.black
                                            : Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.delete,
                                      size: 18,
                                      color: Colors.red,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Eliminar'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hola, $nombreUsuario 👋'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _cerrarSesion(context),
          ),
        ],
        centerTitle: true,
      ),
      drawer: buildDrawer(),
      body: buildContenido(),
    );
  }

  Widget buildFiltroTipo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: const Text('Todos'),
          selected: filtroTipo == 'todos',
          onSelected: (_) => setState(() => filtroTipo = 'todos'),
        ),
        const SizedBox(width: 10),
        ChoiceChip(
          label: const Text('Ingresos'),
          selected: filtroTipo == 'ingresos',
          onSelected: (_) => setState(() => filtroTipo = 'ingresos'),
        ),
        const SizedBox(width: 10),
        ChoiceChip(
          label: const Text('Gastos'),
          selected: filtroTipo == 'gastos',
          onSelected: (_) => setState(() => filtroTipo = 'gastos'),
        ),
      ],
    );
  }

  Widget buildMovimientos() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          buildResumen(),
          const SizedBox(height: 20),
          buildFiltroTipo(),
          const SizedBox(height: 20),

          Expanded(
            child: movimientosPorTipo.isEmpty
                ? const Center(child: Text('No hay movimientos'))
                : ListView.builder(
                    itemCount: movimientosPorTipo.length,
                    itemBuilder: (context, index) {
                      final mov = movimientosPorTipo[index];

                      return Card(
                        child: ListTile(
                          leading: Icon(
                            mov.esIngreso
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: mov.esIngreso ? Colors.green : Colors.red,
                          ),
                          title: Text(
                            '${mov.esIngreso ? '+' : '-'} S/ ${mov.monto.toStringAsFixed(2)}',
                          ),
                          subtitle: Text('${mov.nota}\n${mov.metodoPago}'),
                          trailing: Text(
                            '${mov.fecha.day}/${mov.fecha.month}/${mov.fecha.year}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget buildGrafico() {
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY:
              (totalIngresos > totalGastos ? totalIngresos : totalGastos) + 50,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false), // 👈 CLAVE
            ),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                getTitlesWidget: (value, meta) {
                  return Text(
                    'S/ ${value.toInt()}',
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 0:
                      return const Text('Ingresos');
                    case 1:
                      return const Text('Gastos');
                    default:
                      return const Text('');
                  }
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: totalIngresos,
                  color: Colors.green,
                  width: 28,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: totalGastos,
                  color: Colors.red,
                  width: 28,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildGraficoIngresosVsGastos() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Ingresos vs Gastos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            buildGrafico(), // 👈 tu gráfico actual intacto
          ],
        ),
      ),
    );
  }

  Widget buildGraficoGastosPorCategoria() {
    final data = gastosPorCategoria;

    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'No hay gastos registrados para mostrar',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final total = data.values.fold(0.0, (a, b) => a + b);

    final colores = [
      Colors.red,
      Colors.orange,
      Colors.blue,
      Colors.purple,
      Colors.teal,
      Colors.brown,
    ];

    int index = 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Gastos por categoría',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: data.entries.map((entry) {
                    final porcentaje = (entry.value / total) * 100;
                    final color = colores[index % colores.length];
                    index++;

                    return PieChartSectionData(
                      value: entry.value,
                      color: color,
                      radius: 60,
                      title: '${porcentaje.toStringAsFixed(1)}%',
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // LEYENDA
            Column(
              children: data.entries.map((entry) {
                final color =
                    colores[data.keys.toList().indexOf(entry.key) %
                        colores.length];

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(entry.key)),
                      Text(
                        'S/ ${entry.value.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildResumen() {
    return Row(
      children: [
        Expanded(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: _resumenItem('Ingresos', totalIngresos, Colors.green),
            ),
          ),
        ),
        Expanded(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: _resumenItem('Gastos', totalGastos, Colors.red),
            ),
          ),
        ),
        Expanded(
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: _resumenItem('Saldo', saldo, Colors.lightBlue),
            ),
          ),
        ),
      ],
    );
  }

  Widget _resumenItem(String label, double monto, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 5),
        Text(
          'S/ ${monto.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    montoController.dispose();
    notaController.dispose();
    super.dispose();
  }
}
