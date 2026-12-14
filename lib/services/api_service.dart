import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiService {
  static const String _clave = String.fromEnvironment(
    'DASHBOARD_STATS_KEY',
    defaultValue: '5772db14b1c14dec95b066007f639003778b84785ae740408e11c2a85df92816',
  );

  static Map<String, String> get _headers => {
        'Authorization': 'Bearer $_clave',
        'Content-Type': 'application/json',
      };

  // ===== ACTIVIDAD DIARIA ANÓNIMA =====
  static Future<List<dynamic>> getActividadDiaria() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/actividad-diaria'),
      headers: _headers,
    ).timeout(const Duration(seconds: 15));

    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }

    throw Exception('Error actividad diaria: ${res.statusCode}');
  }

  // ===== RESUMEN =====
  static Future<Map<String, dynamic>> getResumen() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.resumen}'),
      headers: _headers,
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  // ===== USUARIOS =====
  static Future<List<dynamic>> getUsuarios() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.usuarios}'),
      headers: _headers,
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  static Future<Map<String, dynamic>> getDetalleUsuario(String uid) async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/usuarios/$uid/detalle'),
      headers: _headers,
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  // ===== PRODUCTOS =====
  static Future<List<dynamic>> getProductos() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.productos}'),
      headers: _headers,
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  // ===== DENUNCIAS =====
  static Future<int> getDenunciasNuevasCount() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/denuncias/contador'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['nuevas'] ?? 0;
    }
    throw Exception('Error ${res.statusCode}');
  }

  static Future<List<dynamic>> getDenunciasNuevas() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/denuncias/nuevas'),
      headers: _headers,
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  static Future<List<dynamic>> getDenunciasArchivadas() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/denuncias/archivadas'),
      headers: _headers,
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  static Future<void> archivarDenuncia(int id) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/denuncias/$id/archivar'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}');
    }
  }

  static Future<void> desarchivarDenuncia(int id) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/denuncias/$id/desarchivar'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}');
    }
  }

  // ===== NOTIFICACIONES MASIVAS =====
  static Future<Map<String, dynamic>> enviarNotificacion({
    required String titulo,
    required String mensaje,
    required String tipo,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/notificaciones/enviar'),
      headers: _headers,
      body: jsonEncode({
        'titulo': titulo,
        'mensaje': mensaje,
        'tipo': tipo,
      }),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}: ${res.body}');
  }

  static Future<List<dynamic>> getHistorialNotificaciones() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/notificaciones/historial'),
      headers: _headers,
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  // ===== ADMINISTRAR SANCIONES REALES =====
  static Future<void> corregirAsistencia(
    String uid, {
    required String tipo,
    bool todas = false,
  }) async {
    final res = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}/api/admin/usuarios/$uid/asistencia/corregir',
      ),
      headers: _headers,
      body: jsonEncode({
        'tipo': tipo,
        'todas': todas,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> eliminarSancion(
    String uid, {
    required String tipo,
    required String id,
  }) async {
    final res = await http.delete(
      Uri.parse(
        '${ApiConfig.baseUrl}/api/admin/usuarios/$uid/sanciones/$tipo/$id',
      ),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> levantarSuspension(
    String uid,
    String id,
  ) async {
    final res = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}/api/admin/usuarios/$uid/suspensiones/$id/levantar',
      ),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> anularTardanza(
    String uid,
    String id,
  ) async {
    final res = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}/api/admin/usuarios/$uid/tardanzas/$id/anular',
      ),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  // ===== ACCIONES DE USUARIO (sanciones) =====
  static Future<void> enviarMensajeUsuario(
    String uid, {
    required String titulo,
    required String mensaje,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/usuarios/$uid/mensaje'),
      headers: _headers,
      body: jsonEncode({
        'titulo': titulo,
        'mensaje': mensaje,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> advertirUsuario(
    String uid, {
    required String motivo,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/usuarios/$uid/advertir'),
      headers: _headers,
      body: jsonEncode({'motivo': motivo}),
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> suspenderUsuario(
    String uid, {
    required String motivo,
    required int dias,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/usuarios/$uid/suspender'),
      headers: _headers,
      body: jsonEncode({
        'motivo': motivo,
        'dias': dias,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> banearUsuario(
    String uid, {
    required String motivo,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/usuarios/$uid/banear'),
      headers: _headers,
      body: jsonEncode({'motivo': motivo}),
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> desbanearUsuario(String uid) async {
    final res = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}/api/admin/usuarios/${Uri.encodeComponent(uid)}/desbanear',
      ),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      String mensaje = 'Error ${res.statusCode}';

      try {
        final data = jsonDecode(res.body);
        mensaje = data['error'] ?? mensaje;
      } catch (_) {}

      throw Exception(mensaje);
    }
  }

  static Future<void> reactivarUsuario(String uid) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/usuarios/$uid/reactivar'),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  // ===== PRODUCTOS =====
  static Future<void> eliminarProducto(int id) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/productos/$id/eliminar'),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> restaurarProducto(int id) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/productos/$id/restaurar'),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  // ===== SOPORTE =====
  static Future<int> getSoporteNuevosCount() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/soporte/contador'),
      headers: _headers,
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['nuevos'] ?? 0;
    }

    throw Exception('Error ${res.statusCode}');
  }

  static Future<List<dynamic>> getSoporteNuevos() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/soporte/nuevos'),
      headers: _headers,
    );

    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  static Future<List<dynamic>> getSoporteRespondidos() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/soporte/respondidos'),
      headers: _headers,
    );

    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}');
  }

  static Future<void> responderSoporte(int id, String respuesta) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/soporte/$id/responder'),
      headers: _headers,
      body: jsonEncode({'respuesta': respuesta}),
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<void> marcarSoporteLeido(int id) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/soporte/$id/leido'),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}');
    }
  }

  static Future<void> cerrarSoporte(int id) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/admin/soporte/$id/cerrar'),
      headers: _headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode}');
    }
  }

  // ===== TESTERS =====
  static Future<Map<String, dynamic>> getTestersEstadoGlobal() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/tester/estado-global'),
      headers: _headers,
    );

    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('Error al cargar estado global de testers');
  }

  static Future<Map<String, dynamic>> getTestersCupo() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/tester/cupo'),
      headers: _headers,
    );

    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('Error al cargar cupo de testers');
  }

  static Future<List<dynamic>> getTestersLista() async {
    final r = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/tester/lista'),
      headers: _headers,
    );

    if (r.statusCode == 200) return jsonDecode(r.body);
    throw Exception('Error al cargar lista de testers');
  }
}