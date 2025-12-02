import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../routes/app_routes.dart';
import '../service/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController cedulaController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  bool get isDayMode {
    final hour = DateTime.now().hour;
    return hour >= 5 && hour < 18;
  }

  @override
  void dispose() {
    cedulaController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  isDayMode
                      ? 'assets/images/background.png'
                      : 'assets/images/background1.png',
                  fit: BoxFit.cover,
                ),
              ),

              if (isDayMode)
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
                      mainAxisAlignment: keyboardOpen
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      children: [
                        SizedBox(height: keyboardOpen ? 5 : 40),

                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: isDayMode
                                ? const Color(0xFF79A8BE).withOpacity(0.20)
                                : const Color(0xFFAAAACC).withOpacity(0.20),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isDayMode
                                  ? Colors.white.withOpacity(0.8)
                                  : const Color(0xFFAAAACC).withOpacity(0.8),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 5),
                              Image.asset(
                                'assets/images/logo.png',
                                width: constraints.maxWidth * 0.35,
                              ),

                              const SizedBox(height: 10),
                              const Text(
                                "Bienvenidos a Alerta Comunitaria",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 25),

                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Correo Electrónico",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 15,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 6),
                              TextField(
                                controller: cedulaController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText: "Ingresa tu correo",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 18),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Contraseña",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 15,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 6),
                              TextField(
                                controller: passwordController,
                                obscureText: obscurePassword,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        obscurePassword = !obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                              ),

                              const SizedBox(height: 25),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 15),
                                    backgroundColor: const Color(0xFF007BFF),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: _isLoading ? null : _handleLogin,
                                  child: _isLoading
                                      ? const CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        )
                                      : const Text(
                                          "Iniciar Sesión",
                                          style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              Text(
                                "O inicia sesión con",
                                style: TextStyle(
                                  color: isDayMode ? Colors.black54 : Colors.white70,
                                ),
                              ),

                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: _isGoogleLoading ? null : _handleGoogleLogin,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: Colors.black12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (_isGoogleLoading)
                                        const CircularProgressIndicator(strokeWidth: 2)
                                      else ...[
                                        Image.asset(
                                          "assets/images/google.png",
                                          width: 22,
                                        ),
                                        const SizedBox(width: 10),
                                        const Text(
                                          "Google",
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 25),
                            ],
                          ),
                        ),

                        SizedBox(height: keyboardOpen ? 10 : 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "¿No tienes una cuenta?",
                              style: TextStyle(color: Colors.white),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () {
                                AppRoutes.navigateTo(context, AppRoutes.register);
                              },
                              child: const Text(
                                "Registrarse",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: keyboardOpen ? 10 : 30),
                      ],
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

  // ===========================================================
  // LOGIN NORMAL
  // ===========================================================
  Future<void> _handleLogin() async {
    final email = cedulaController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty) return _showSnack('Por favor ingresa tu correo');
    if (password.isEmpty) return _showSnack('Por favor ingresa tu contraseña');

    setState(() => _isLoading = true);

    final result = await AuthService.login(
      email: email,
      password: password,
    );

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      AppRoutes.navigateAndClearStack(context, AppRoutes.home);
    } else {
      _showSnack(result['message'] ?? 'Error al iniciar sesión');
    }
  }

  // ===========================================================
  // LOGIN CON GOOGLE + BACKEND + SAVE userId
  // ===========================================================
  Future<void> _handleGoogleLogin() async {
    try {
      setState(() => _isGoogleLoading = true);

      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => _isGoogleLoading = false);
        return; 
      }

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final firebaseUser = userCredential.user;

      if (firebaseUser != null) {
        // 🔵 MANDAR A TU BACKEND PARA CREAR / ACTUALIZAR / OBTENER USUARIO
        final result = await AuthService.loginGoogle(
          email: firebaseUser.email!,
          nombre: firebaseUser.displayName,
          fotoUrl: firebaseUser.photoURL,
        );

        if (result['success'] == true) {
          AppRoutes.navigateAndClearStack(context, AppRoutes.home);
        } else {
          _showSnack(result['message'] ?? "Error en login Google");
        }
      }

      setState(() => _isGoogleLoading = false);
    } catch (e) {
      setState(() => _isGoogleLoading = false);
      _showSnack('Error al iniciar con Google: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }
}
