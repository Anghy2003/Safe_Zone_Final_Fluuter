import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../routes/app_routes.dart';
import '../service/auth_service.dart';
import '../models/usuario.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _currentIndex = 3;

  Usuario? _usuario;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserFromBackend();
  }

  Future<void> _loadUserFromBackend() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');

    if (userId == null) {
      // No hay usuario guardado (no se ha logueado bien)
      setState(() {
        _usuario = null;
        _isLoading = false;
      });
      return;
    }

    final usuario = await AuthService.getUsuario(userId);

    setState(() {
      _usuario = usuario;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    // Mientras carga del backend
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Valores por defecto si algo viene nulo
    final nombre = _usuario?.nombre ?? 'Sin nombre';
    final email = _usuario?.email ?? 'No disponible';
    final telefono = _usuario?.telefono ?? 'No disponible';
    final tipoUsuario = _usuario?.activo == false ? 'Inactivo' : 'Miembro';
    final fotoUrl = _usuario?.fotoUrl;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo completo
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

          // Contenido
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const SizedBox(height: 15),

                // Tarjeta de perfil
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // Tarjeta principal
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF79A8BE).withOpacity(0.20),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.8),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              // Header con botón atrás
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => AppRoutes.goBack(context),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.arrow_back_ios, size: 18),
                                        SizedBox(width: 5),
                                        Text(
                                          "Perfil",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 25),

                              // Avatar
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: (fotoUrl != null &&
                                          fotoUrl.isNotEmpty)
                                      ? Image.network(
                                          fotoUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error,
                                              stackTrace) {
                                            return Container(
                                              color: Colors.grey.shade300,
                                              child: const Icon(
                                                Icons.person,
                                                size: 50,
                                                color: Colors.grey,
                                              ),
                                            );
                                          },
                                        )
                                      : Container(
                                          color: Colors.grey.shade300,
                                          child: const Icon(
                                            Icons.person,
                                            size: 50,
                                            color: Colors.grey,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 30),

                              // Campos de información
                              _buildInfoField(
                                label: 'Nombre',
                                value: nombre,
                                icon: Icons.person_outline,
                              ),

                              const SizedBox(height: 20),

                              _buildInfoField(
                                label: 'Email',
                                value: email,
                                icon: Icons.email_outlined,
                              ),

                              const SizedBox(height: 20),

                              _buildInfoField(
                                label: 'Teléfono',
                                value: telefono,
                                icon: Icons.phone_outlined,
                              ),

                              const SizedBox(height: 20),

                              _buildInfoField(
                                label: 'Tipo de Usuario',
                                value: tipoUsuario,
                                icon: Icons.badge_outlined,
                              ),

                              const SizedBox(height: 30),

                              // Botón Cerrar Sesión
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _handleLogout,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFE53935),
                                    foregroundColor: Colors.white,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(Icons.logout),
                                  label: const Text(
                                    "Cerrar Sesión",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),
                            ],
                          ),
                        ),

                        // Espacio para el navbar
                        SizedBox(height: 100 + bottomPadding),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Navigation Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavBar(bottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.black.withOpacity(0.5),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFF007BFF),
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomNavBar(double bottomPadding) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsets.only(top: 12, bottom: bottomPadding + 10),
          decoration: BoxDecoration(
            color: const Color(0xFF072446).withOpacity(0.15),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 'Home', 0),
              _buildNavItem(Icons.contact_mail, 'Contactos', 1),
              _buildNavItem(Icons.explore, 'Explore', 2),
              _buildNavItem(Icons.person, 'Comunidad', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = false; // Perfil no está en el navbar
    final color = isActive ? const Color(0xFF007BFF) : Colors.white;

    return GestureDetector(
      onTap: () => _onNavTap(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onNavTap(int index) {
    if (index == _currentIndex) return;

    switch (index) {
      case 0:
        AppRoutes.navigateAndReplace(context, AppRoutes.home);
        break;
      case 1:
        AppRoutes.navigateAndReplace(context, AppRoutes.contacts);
        break;
      case 2:
        AppRoutes.navigateAndReplace(context, AppRoutes.explore);
        break;
      case 3:
        AppRoutes.navigateAndReplace(context, AppRoutes.community);
        break;
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cerrar Sesión"),
        content: const Text("¿Estás seguro que deseas cerrar sesión?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () async {
              // Limpiar datos locales
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              if (mounted) {
                Navigator.pop(context);
                AppRoutes.navigateAndClearStack(context, AppRoutes.login);
              }
            },
            child: const Text(
              "Salir",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
