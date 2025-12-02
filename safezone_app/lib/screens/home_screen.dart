import 'package:flutter/material.dart';
import 'dart:ui';

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../routes/app_routes.dart';
import '../service/auth_service.dart';
import 'emergency_report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  String? _photoUrl;       // URL de la foto que viene del backend
  String? _communityName;  // Nombre de la comunidad (cuando lo tengas en backend)
  String _locationLabel = 'Ubicación no disponible';

  // Determinar si es modo día (5 AM - 6 PM)
  bool get isDayMode {
    final hour = DateTime.now().hour;
    return hour >= 5 && hour < 18;
  }

  @override
  void initState() {
    super.initState();
    _loadUserDataFromBackend();
    _loadLocation();
  }

  /// 🔵 Cargar usuario desde backend usando AuthService.getUsuario + getCurrentUserId
  Future<void> _loadUserDataFromBackend() async {
    try {
      final userId = await AuthService.getCurrentUserId();
      if (userId == null) {
        debugPrint('No hay userId guardado en SharedPreferences');
        return;
      }

      final usuario = await AuthService.getUsuario(userId);
      if (!mounted || usuario == null) return;

      setState(() {
        _photoUrl = usuario.fotoUrl;
        // TODO: cuando tu backend devuelva la comunidad del usuario,
        // reemplaza este texto por algo como: usuario.comunidadNombre
        _communityName = 'Mi comunidad'; 
      });
    } catch (e) {
      debugPrint('Error cargando usuario desde backend: $e');
    }
  }

  /// 📍 Cargar ubicación actual
  Future<void> _loadLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationLabel = 'GPS desactivado';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationLabel = 'Permiso de ubicación denegado';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationLabel = 'Ubicación bloqueada en ajustes';
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final barrio = p.subLocality;
        final ciudad = p.locality;

        setState(() {
          _locationLabel = (barrio != null && barrio.isNotEmpty)
              ? barrio
              : (ciudad ?? 'Ubicación actual');
        });
      } else {
        setState(() {
          _locationLabel =
              '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        });
      }
    } catch (e) {
      setState(() {
        _locationLabel = 'Error obteniendo ubicación';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          // Fondo completo - cambia según modo día/noche
          Positioned.fill(
            child: Image.asset(
              isDayMode 
                  ? 'assets/images/background.png'
                  : 'assets/images/background1.png',
              fit: BoxFit.cover,
            ),
          ),

          // Degradado superior para legibilidad (solo en modo día)
          if (isDayMode)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.of(context).size.height * 0.45,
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

          // Contenido principal
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const SizedBox(height: 10),

                // Header con avatar, comunidad y ubicación
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      // Avatar del usuario
                      GestureDetector(
                        onTap: () => AppRoutes.navigateTo(
                          context,
                          AppRoutes.profile,
                        ),
                        child: Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFF007BFF),
                              width: 2,
                            ),
                          ),
                          child: ClipOval(
                            child: (_photoUrl != null &&
                                    _photoUrl!.trim().isNotEmpty)
                                ? Image.network(
                                    _photoUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.person,
                                        color: Color(0xFF007BFF),
                                        size: 25,
                                      );
                                    },
                                  )
                                : const Icon(
                                    Icons.person,
                                    color: Color(0xFF007BFF),
                                    size: 25,
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Comunidad + ubicación
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nombre de la comunidad
                            Text(
                              _communityName ?? 'Sin comunidad',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Current location",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _locationLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.white,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ilustración + título
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Comunica tu\nemergencia",
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Informa tu emergencia aquí",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Image.asset(
                              'assets/images/emergency_illustration.png',
                              width: 120,
                              height: 120,
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(width: 120, height: 120);
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Tarjeta SOS
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 30),
                          decoration: BoxDecoration(
                            color: isDayMode
                                ? const Color(0xFF79A8BE).withOpacity(0.25)
                                : const Color(0xFFAAAACC).withOpacity(0.25),
                            borderRadius: BorderRadius.circular(25),
                            border: isDayMode
                                ? null
                                : Border.all(
                                    color: const Color(0xFFAAAACC)
                                        .withOpacity(0.5),
                                    width: 1.5,
                                  ),
                          ),
                          child: Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 160,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        const Color(0xFFFF6B6B)
                                            .withOpacity(0.15),
                                        const Color(0xFFFF6B6B)
                                            .withOpacity(0.0),
                                      ],
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onLongPress: _handleSOS,
                                  child: Container(
                                    width: 130,
                                    height: 130,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: const RadialGradient(
                                        colors: [
                                          Color(0xFFFF6B6B),
                                          Color(0xFFEE5A5A),
                                          Color(0xFFDD4A4A),
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFFF6B6B)
                                              .withOpacity(0.4),
                                          blurRadius: 25,
                                          spreadRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "SOS",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 34,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          "Presione 3 segundos",
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Center(
                          child: Text(
                            "Cual es tu emergencia?",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: isDayMode ? Colors.black87 : Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Botones Emergencias - fila 1
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildEmergencyButton(
                                icon: Icons.local_hospital,
                                label: "Medica",
                                colors: const [
                                  Color(0xFF4DD0E1),
                                  Color(0xFF0097A7)
                                ],
                              ),
                              _buildEmergencyButton(
                                icon: Icons.local_fire_department,
                                label: "Fuego",
                                colors: const [
                                  Color(0xFFFF7043),
                                  Color(0xFFF4511E)
                                ],
                              ),
                              _buildEmergencyButton(
                                icon: Icons.warning_amber,
                                label: "Desastre",
                                colors: const [
                                  Color(0xFF5C9ECC),
                                  Color(0xFF1E88E5)
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Botones Emergencias - fila 2
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildEmergencyButton(
                                icon: Icons.car_crash,
                                label: "Accidentes",
                                colors: const [
                                  Color(0xFFBA68C8),
                                  Color(0xFF8E24AA)
                                ],
                              ),
                              _buildEmergencyButton(
                                icon: Icons.flash_on,
                                label: "Violencia",
                                colors: const [
                                  Color(0xFFF06292),
                                  Color(0xFFD81B60)
                                ],
                              ),
                              _buildEmergencyButton(
                                icon: Icons.person_off,
                                label: "Robo",
                                colors: const [
                                  Color(0xFFFAD65D),
                                  Color(0xFFC9A437)
                                ],
                              ),
                            ],
                          ),
                        ),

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

  Widget _buildBottomNavBar(double bottomPadding) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsets.only(top: 12, bottom: bottomPadding + 10),
          decoration: BoxDecoration(
            color: isDayMode
                ? const Color(0xFF072446).withOpacity(0.15)
                : const Color(0xFFAAAACC).withOpacity(0.50),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home, 'Home', 0),
              _buildNavItem(Icons.contact_mail, 'Contactos', 1),
              _buildNavItem(Icons.explore, 'Explore', 2),
              _buildNavItem(Icons.chat_bubble, 'Comunidad', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _currentIndex == index;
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

  Widget _buildEmergencyButton({
    required IconData icon,
    required String label,
    required List<Color> colors,
  }) {
    return GestureDetector(
      onTap: () => _handleEmergencyType(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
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

  void _handleSOS() {
    print("SOS activado!");
  }

  void _handleEmergencyType(String type) {
    IconData icon;
    List<Color> colors;

    switch (type) {
      case 'Medica':
        icon = Icons.local_hospital;
        colors = const [Color(0xFF4DD0E1), Color(0xFF0097A7)];
        break;
      case 'Fuego':
        icon = Icons.local_fire_department;
        colors = const [Color(0xFFFF7043), Color(0xFFF4511E)];
        break;
      case 'Desastre':
        icon = Icons.warning_amber;
        colors = const [Color(0xFF5C9ECC), Color(0xFF1E88E5)];
        break;
      case 'Accidentes':
        icon = Icons.car_crash;
        colors = const [Color(0xFFBA68C8), Color(0xFF8E24AA)];
        break;
      case 'Violencia':
        icon = Icons.flash_on;
        colors = const [Color(0xFFF06292), Color(0xFFD81B60)];
        break;
      case 'Robo':
        icon = Icons.person_off;
        colors = const [Color(0xFFFAD65D), Color(0xFFC9A437)];
        break;
      default:
        icon = Icons.warning;
        colors = [Colors.grey, Colors.grey.shade700];
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EmergencyReportScreen(
          emergencyType: type,
          icon: icon,
          colors: colors,
        ),
      ),
    );
  }
}
