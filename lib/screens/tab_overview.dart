import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'denuncias_screen.dart';

class TabOverview extends StatefulWidget {
  const TabOverview({super.key});

  @override
  State<TabOverview> createState() => _TabOverviewState();
}

class _TabOverviewState extends State<TabOverview> {
  Map<String, dynamic>? _data;
  int _denunciasNuevas = 0;
  bool _loading = true;
  String? _error;

  List<dynamic> _actividadDiaria = [];
  String? _errorActividad;
  int _periodoActividad = 7;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.getResumen();
      final nuevas = await ApiService.getDenunciasNuevasCount();

      List<dynamic> actividad = [];
      String? errorActividad;

      try {
        actividad = await ApiService.getActividadDiaria();
      } catch (e) {
        errorActividad = e.toString();
      }

      if (!mounted) return;

      setState(() {
        _actividadDiaria = actividad;
        _errorActividad = errorActividad;
        _data = data;
        _denunciasNuevas = nuevas;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _abrirDenuncias() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DenunciasScreen()),
    );
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen General'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _cargar, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _errorWidget()
              : RefreshIndicator(
                  onRefresh: _cargar,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      GridView.count(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.1,
                        children: [
                          _kpi('Usuarios', _data!['total_usuarios'],
                              Icons.people, Colors.blue),
                          _kpi('Productos', _data!['total_productos'],
                              Icons.shopping_bag, Colors.orange),
                          _kpi('Activos', _data!['productos_activos'],
                              Icons.check_circle, Colors.green),
                          _kpi('Pendientes', _data!['productos_pendientes'],
                              Icons.hourglass_top, Colors.amber),
                          _kpi('Chats', _data!['total_chats'],
                              Icons.chat, Colors.purple),
                          _kpi(
                            'Denuncias',
                            _data!['total_denuncias'],
                            Icons.report,
                            Colors.red,
                            badge: _denunciasNuevas,
                            onTap: _abrirDenuncias,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      _graficaActividad(),
                    ],
                  ),
                ),
    );
  }

  int _cantidadActividad(dynamic fila) {
    return int.tryParse(
      fila['conexiones'].toString(),
    ) ?? 0;
  }

  Widget _graficaActividad() {

    if (_errorActividad != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Actividad diaria anónima'),
              Text(_errorActividad!),
              TextButton(
                onPressed: _cargar,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (_actividadDiaria.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('Sin registros de actividad'),
        ),
      );
    }

    final hoy = _cantidadActividad(
      _actividadDiaria.last,
    );

    final ayer = _actividadDiaria.length > 1
        ? _cantidadActividad(
            _actividadDiaria[_actividadDiaria.length - 2],
          )
        : 0;

    final datos = _actividadDiaria.reversed
        .take(_periodoActividad)
        .toList()
        .reversed
        .toList();

    int maximo = 1;

    for (final fila in datos) {
      final cantidad = _cantidadActividad(fila);

      if (cantidad > maximo) {
        maximo = cantidad;
      }
    }

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Actividad diaria anónima',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            const Text(
              'Conexiones diarias registradas',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            Row(
              children: [

                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '$hoy',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                      const Text('Hoy'),
                    ],
                  ),
                ),

                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '$ayer',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('Ayer'),
                    ],
                  ),
                ),

              ],
            ),

            const SizedBox(height: 20),

            Wrap(
              spacing: 8,
              children: [7, 30, 90].map((dias) {

                return ChoiceChip(
                  label: Text('$dias días'),
                  selected: _periodoActividad == dias,
                  onSelected: (_) {
                    setState(() {
                      _periodoActividad = dias;
                    });
                  },
                );

              }).toList(),
            ),

            const SizedBox(height: 24),

            SizedBox(
              height: 220,
              child: LayoutBuilder(
                builder: (context, constraints) {

                  final anchoCalculado =
                      constraints.maxWidth / datos.length;

                  final anchoBarra = anchoCalculado < 38
                      ? 38.0
                      : anchoCalculado;

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: datos.map((fila) {

                        final cantidad =
                            _cantidadActividad(fila);

                        final fecha =
                            fila['fecha'].toString();

                        final etiqueta =
                            '${fecha.substring(8, 10)}/${fecha.substring(5, 7)}';

                        final altura =
                            cantidad / maximo * 150;

                        return SizedBox(
                          width: anchoBarra,
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.end,
                            children: [

                              Text(
                                '$cantidad',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Tooltip(
                                message:
                                    '$fecha: $cantidad conexiones',
                                child: Container(
                                  width: 22,
                                  height: altura < 2
                                      ? 2.0
                                      : altura,
                                  decoration: BoxDecoration(
                                    color: cantidad == 0
                                        ? Colors.grey.shade300
                                        : Colors.indigo,
                                    borderRadius:
                                        const BorderRadius.vertical(
                                      top: Radius.circular(5),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                etiqueta,
                                style: const TextStyle(
                                  fontSize: 10,
                                ),
                              ),

                            ],
                          ),
                        );

                      }).toList(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Hora de Costa Rica',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _kpi(
    String titulo,
    dynamic valor,
    IconData icono,
    Color color, {
    int badge = 0,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Card(
        elevation: 3,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icono, size: 36, color: color),
                  const SizedBox(height: 8),
                  Text(
                    '$valor',
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(titulo, style: TextStyle(color: Colors.grey[700])),
                ],
              ),
            ),
            if (badge > 0)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withValues(alpha: 0.4),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Text(
                    badge > 99 ? '99+' : '$badge',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _errorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _cargar, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}