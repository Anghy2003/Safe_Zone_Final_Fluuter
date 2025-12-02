// lib/services/auth_service.dart
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/usuario.dart';

class AuthService {
  /// IMPORTANTE:
  /// - Emulador Android: http://10.0.2.2:8080/api
  /// - Celular físico (LAN): http://TU_IP_PC:8080/api
  ///   (ahora mismo estás usando 192.168.3.25)
  // static const String baseUrl = 'http://10.0.2.2:8080/api';
  static const String baseUrl = 'http://192.168.56.26:8080/api';

  // Headers comunes
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// 🟢 REGISTRO - POST /api/usuarios
  static Future<Map<String, dynamic>> registrar({
    required String nombre,
    String? apellido,
    required String email,
    String? telefono,
    required String password,
    String? fotoUrl,
  }) async {
    try {
      // Creamos objeto Usuario (modelo de Flutter)
      final usuario = Usuario(
        nombre: nombre,
        apellido: apellido,
        email: email,
        telefono: telefono,
        fotoUrl: fotoUrl,
        activo: true,
      );

      // IMPORTANTE: toJsonRegistro debe mandar "passwordHash"
      final bodyJson = usuario.toJsonRegistro(password);

      final response = await http.post(
        Uri.parse('$baseUrl/usuarios'),
        headers: headers,
        body: jsonEncode(bodyJson),
      );

      print('Status Code REGISTRO: ${response.statusCode}');
      print('Response Body REGISTRO: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final usuarioCreado = Usuario.fromJson(data);

        // Guardar SOLO el id del usuario
        await _saveUserData(usuarioCreado);

        return {
          'success': true,
          'message': 'Usuario registrado exitosamente',
          'usuario': usuarioCreado,
        };
      } else {
        String errorMessage = 'Error al registrar usuario';

        try {
          final errorData = jsonDecode(response.body);
          errorMessage = errorData['message'] ?? errorMessage;
        } catch (_) {
          errorMessage = response.body;
        }

        return {'success': false, 'message': errorMessage};
      }
    } on SocketException {
      return {
        'success': false,
        'message': 'No hay conexión a internet. Verifica tu conexión.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error inesperado: ${e.toString()}',
      };
    }
  }

  /// 🔐 LOGIN - POST /api/usuarios/login
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final bodyJson = {
        'email': email,
        'password': password,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/usuarios/login'),
        headers: headers,
        body: jsonEncode(bodyJson),
      );

      print('Status Code LOGIN: ${response.statusCode}');
      print('Response Body LOGIN: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final usuario = Usuario.fromJson(data);

        // Guardar SOLO el id del usuario
        await _saveUserData(usuario);

        return {
          'success': true,
          'message': 'Inicio de sesión exitoso',
          'usuario': usuario,
        };
      } else if (response.statusCode == 401) {
        // El backend devuelve {"message": "..."}
        try {
          final errorData = jsonDecode(response.body);
          return {
            'success': false,
            'message': errorData['message'] ?? 'Credenciales incorrectas',
          };
        } catch (_) {
          return {
            'success': false,
            'message': 'Credenciales incorrectas',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'Error al conectar con el servidor',
        };
      }
    } on SocketException {
      return {
        'success': false,
        'message': 'No hay conexión a internet',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// 🔵 LOGIN CON GOOGLE (cuando tengas el endpoint en tu backend)
  /// POST /api/usuarios/google-login
  static Future<Map<String, dynamic>> loginGoogle({
    required String email,
    String? nombre,
    String? fotoUrl,
  }) async {
    try {
      final bodyJson = {
        'email': email,
        'nombre': nombre,
        'fotoUrl': fotoUrl,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/usuarios/google-login'),
        headers: headers,
        body: jsonEncode(bodyJson),
      );

      print('Status Code LOGIN GOOGLE: ${response.statusCode}');
      print('Response Body LOGIN GOOGLE: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final usuario = Usuario.fromJson(data);

        await _saveUserData(usuario); // guarda solo id

        return {
          'success': true,
          'usuario': usuario,
        };
      } else {
        String msg = 'Error al iniciar sesión con Google';
        try {
          final errorData = jsonDecode(response.body);
          msg = errorData['message'] ?? msg;
        } catch (_) {}
        return {'success': false, 'message': msg};
      }
    } on SocketException {
      return {
        'success': false,
        'message': 'No hay conexión a internet',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error inesperado en login Google: $e',
      };
    }
  }

  /// 🔍 Obtener usuario por ID - GET /api/usuarios/{id}
  static Future<Usuario?> getUsuario(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/usuarios/$id'),
        headers: headers,
      );

      print('Status Code GET USUARIO: ${response.statusCode}');
      print('Response Body GET USUARIO: ${response.body}');

      if (response.statusCode == 200) {
        return Usuario.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      print('Error al obtener usuario: $e');
      return null;
    }
  }

  /// 💾 Guardar info del usuario en SharedPreferences
  /// Ahora SOLO guardamos el ID. El resto se consulta siempre al backend.
  static Future<void> _saveUserData(Usuario usuario) async {
    final prefs = await SharedPreferences.getInstance();

    if (usuario.id != null) {
      await prefs.setInt('userId', usuario.id!);
    }
  }

  /// Helper por si quieres obtener el id rápido en otras pantallas
  static Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userId');
  }
}
