import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safezone_app/service/cloudinary_service.dart';

import '../routes/app_routes.dart';
import '../service/auth_service.dart';

class VerifyCommunityScreen extends StatefulWidget {
  const VerifyCommunityScreen({super.key});

  @override
  State<VerifyCommunityScreen> createState() => _VerifyCommunityScreenState();
}

class _VerifyCommunityScreenState extends State<VerifyCommunityScreen> {
  // 5 dígitos
  final List<TextEditingController> codeControllers = List.generate(
    5,
    (index) => TextEditingController(),
  );
  final List<FocusNode> focusNodes = List.generate(5, (index) => FocusNode());

  bool _isLoading = false;

  // Datos que llegan desde RegisterScreen
  Map<String, dynamic>? _registroData;
  File? _imageFile;

  // Backend:
  static const String _baseUrl = 'http://192.168.3.25:8080';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_registroData == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic>) {
        _registroData = args;

        final String? imagePath = _registroData!['imagePath'] as String?;
        if (imagePath != null && imagePath.isNotEmpty) {
          _imageFile = File(imagePath);
        }
      }
    }
  }

  @override
  void dispose() {
    for (var c in codeControllers) {
      c.dispose();
    }
    for (var f in focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // Fondo
              Positioned.fill(
                child: Image.asset(
                  'assets/images/background.png',
                  fit: BoxFit.cover,
                ),
              ),

              // Degradado superior
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: MediaQuery.of(context).size.height * 0.5,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF1A3A5C).withOpacity(0.95),
                        const Color(0xFF1A3A5C).withOpacity(0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 60),

                        // Tarjeta principal
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: const Color(0xFF79A8BE).withOpacity(0.20),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.8),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 20),

                              const Text(
                                "Código de la comunidad",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),

                              const SizedBox(height: 12),

                              Text(
                                "Ingresa el código con el que tu\ncomunidad fue registrada.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black.withOpacity(0.6),
                                ),
                              ),

                              const SizedBox(height: 35),

                              // Campos de código (5 dígitos)
                              Row(
                                children: List.generate(5, (index) {
                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: SizedBox(
                                        height: 60,
                                        child: TextField(
                                          controller: codeControllers[index],
                                          focusNode: focusNodes[index],
                                          textAlign: TextAlign.center,
                                          keyboardType: TextInputType.number,
                                          maxLength: 1,
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                          decoration: InputDecoration(
                                            counterText: "",
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Colors.grey.shade300,
                                              ),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                color: Colors.grey.shade300,
                                              ),
                                            ),
                                            focusedBorder:
                                                const OutlineInputBorder(
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(12),
                                              ),
                                              borderSide: BorderSide(
                                                color: Color(0xFF007BFF),
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                          onChanged: (value) {
                                            if (value.isNotEmpty &&
                                                index < 4) {
                                              focusNodes[index + 1]
                                                  .requestFocus();
                                            } else if (value.isEmpty &&
                                                index > 0) {
                                              focusNodes[index - 1]
                                                  .requestFocus();
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),

                              const SizedBox(height: 35),

                              // Botón Confirmar
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                    backgroundColor: const Color(0xFF007BFF),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed:
                                      _isLoading ? null : _handleConfirm,
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          "Confirmar",
                                          style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              Text(
                                "Este código lo proporciona el administrador de tu comunidad. Si no lo tienes, solicítalo directamente.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black.withOpacity(0.5),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),

                              const SizedBox(height: 15),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),

              // Botón atrás
              Positioned(
                top: 50,
                left: 16,
                child: GestureDetector(
                  onTap: () => AppRoutes.goBack(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      size: 20,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _handleConfirm() async {
    String code = codeControllers.map((c) => c.text).join();

    if (code.length != 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("El código debe tener 5 dígitos"),
        ),
      );
      return;
    }

    if (_registroData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No se encontraron los datos de registro."),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1) Verificar que el código exista
      final comunidad = await _verifyCode(code);

      if (comunidad == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text("Código inválido. Verifica con tu administrador."),
            ),
          );
        }
        return;
      }

      // 2) Subir imagen a Cloudinary (si hay)
      String? fotoUrl;
      if (_imageFile != null) {
        fotoUrl = await CloudinaryService.uploadImage(_imageFile!);

        if (fotoUrl == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    "No se pudo subir la foto. Inténtalo de nuevo."),
              ),
            );
          }
          return;
        }
      }

      // 3) Registrar usuario recién aquí
      final result = await AuthService.registrar(
        nombre: _registroData!['nombre'],
        apellido: (_registroData!['apellido'] as String).trim().isEmpty
            ? null
            : (_registroData!['apellido'] as String).trim(),
        email: _registroData!['email'],
        telefono: (_registroData!['telefono'] as String).trim().isEmpty
            ? null
            : (_registroData!['telefono'] as String).trim(),
        password: _registroData!['password'],
        fotoUrl: fotoUrl,
      );

      if (result['success'] != true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  result['message'] ?? 'Error al registrar usuario'),
            ),
          );
        }
        return;
      }

      // 4) Obtener el userId guardado por AuthService en SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId');

      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  "No se encontró el usuario actual. Vuelve a iniciar sesión."),
            ),
          );
        }
        return;
      }

      // 5) Unir usuario a la comunidad en el backend
      final joined = await _joinCommunity(userId, code);

      if (joined != null) {
        // Todo OK → ir a pantalla de éxito
        if (mounted) {
          AppRoutes.navigateTo(context, AppRoutes.verifySuccess);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("No se pudo unir a la comunidad"),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                "No se pudo conectar con el servidor. Verifica tu conexión y que el backend esté encendido."),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<Map<String, dynamic>?> _verifyCode(String code) async {
    final url = Uri.parse('$_baseUrl/api/comunidades/codigo/$code');

    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 8)); // para evitar hangs largos

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _joinCommunity(
      int userId, String code) async {
    final url =
        Uri.parse('$_baseUrl/api/comunidades/unirse/$code/usuario/$userId');

    final response = await http
        .post(url)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      return null;
    }
  }
}
