import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;
import '../routes/app_routes.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 2;
  bool _showMap = false;
  late AnimationController _pulseController;
  late MapController _mapController;
  
  // Ubicación actual (Cuenca, Ecuador por defecto)
  double _currentLat = -2.9001;
  double _currentLng = -79.0059;
  bool _isLoadingLocation = false;

  final List<Map<String, dynamic>> _nearbyPeople = [
    {
      'name': 'Sister',
      'lat': -2.8995,
      'lng': -79.0055,
      'image': 'assets/images/avatar1.png',
      'angle': 310,
      'distance': 0.85
    },
    {
      'name': 'Dad',
      'lat': -2.9010,
      'lng': -79.0065,
      'image': 'assets/images/avatar2.png',
      'angle': 45,
      'distance': 0.75
    },
    {
      'name': 'Emy Jackson',
      'lat': -2.8998,
      'lng': -79.0070,
      'image': 'assets/images/avatar3.png',
      'angle': 180,
      'distance': 0.95
    },
    {
      'name': 'Albert',
      'lat': -2.9005,
      'lng': -79.0062,
      'image': 'assets/images/avatar4.png',
      'angle': 250,
      'distance': 1.1
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _mapController = MapController();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        setState(() {
          _currentLat = position.latitude;
          _currentLng = position.longitude;
        });
        
        if (_showMap) {
          _mapController.move(LatLng(_currentLat, _currentLng), 16);
        }
      }
    } catch (e) {
      print('Error obteniendo ubicación: $e');
      // Mantener ubicación por defecto (Cuenca)
    } finally {
      setState(() => _isLoadingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Stack(
        children: [
          _showMap ? _buildOpenStreetMap() : _buildRadarView(),

          // Botón cambiar vista
          Positioned(
            top: MediaQuery.of(context).padding.top + 15,
            left: 15,
            child: GestureDetector(
              onTap: () => setState(() => _showMap = !_showMap),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _showMap ? Icons.radar : Icons.map,
                      color: const Color(0xFF007BFF),
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _showMap ? 'Radar' : 'Mapa',
                      style: const TextStyle(
                        color: Color(0xFF007BFF),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Botones de control del mapa
          if (_showMap)
            Positioned(
              top: MediaQuery.of(context).padding.top + 15,
              right: 15,
              child: Column(
                children: [
                  _buildMapButton(Icons.layers_outlined, _changeMapLayer),
                  const SizedBox(height: 10),
                  _buildMapButton(Icons.my_location, _centerOnUser),
                ],
              ),
            ),

          // Botón navegación
          if (_showMap)
            Positioned(
              bottom: 100 + bottomPadding,
              right: 15,
              child: FloatingActionButton(
                onPressed: () {
                  // TODO: Implementar navegación
                },
                backgroundColor: const Color(0xFF007BFF),
                child: const Icon(Icons.navigation, color: Colors.white),
              ),
            ),

          // Indicador de carga
          if (_isLoadingLocation)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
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

  // MAPA REAL CON OPENSTREETMAP
  Widget _buildOpenStreetMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: LatLng(_currentLat, _currentLng),
        initialZoom: 16.0,
        minZoom: 10.0,
        maxZoom: 18.0,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        // Capa del mapa (OpenStreetMap)
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.safezone.app',
          maxNativeZoom: 19,
        ),
        
        // Círculo de 100 metros
        CircleLayer(
          circles: [
            CircleMarker(
              point: LatLng(_currentLat, _currentLng),
              radius: 100, // Radio en metros
              useRadiusInMeter: true,
              color: const Color(0xFF7C4DFF).withOpacity(0.3),
              borderColor: const Color(0xFF7C4DFF),
              borderStrokeWidth: 2,
            ),
          ],
        ),
        
        // Marcadores de personas cercanas
        MarkerLayer(
          markers: [
            // Marcador del usuario actual
            Marker(
              point: LatLng(_currentLat, _currentLng),
              width: 40,
              height: 40,
              alignment: Alignment.center,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF007BFF),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            
            // Marcadores de personas cercanas
            ..._nearbyPeople.map((person) {
              return Marker(
                point: LatLng(person['lat'], person['lng']),
                width: 50,
                height: 70,
                alignment: Alignment.topCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          person['image'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFF7C4DFF),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 25,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        person['name'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ],
    );
  }

  // Vista Radar
  Widget _buildRadarView() {
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/background.png',
            fit: BoxFit.cover,
          ),
        ),

        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: size.height * 0.35,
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
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 70),
              const Text(
                "ZONA EMERGENCIA",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "Emergencias",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 40),

              Expanded(
                child: Center(
                  child: SizedBox(
                    width: size.width * 0.85,
                    height: size.width * 0.85,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ...List.generate(3, (index) {
                          return AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              final scale = 1.0 + (_pulseController.value * 0.1);
                              return Transform.scale(
                                scale: index == 2 ? scale : 1.0,
                                child: Container(
                                  width: (size.width * 0.85) * (0.4 + (index * 0.3)),
                                  height: (size.width * 0.85) * (0.4 + (index * 0.3)),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF4A90D9)
                                          .withOpacity(0.5 - (index * 0.1)),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        }),

                        CustomPaint(
                          size: Size(size.width * 0.85, size.width * 0.85),
                          painter: RadarLinesPainter(),
                        ),

                        GestureDetector(
                          onTap: () => setState(() => _showMap = true),
                          child: Container(
                            width: 130,
                            height: 130,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                colors: [
                                  Color(0xFFFF8A8A),
                                  Color(0xFFFF6B6B),
                                  Color(0xFFEE5A5A),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF6B6B).withOpacity(0.4),
                                  blurRadius: 30,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _nearbyPeople.length.toString().padLeft(2, '0'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                        ..._nearbyPeople.map((contact) {
                          return _buildContactAvatar(
                            contact: contact,
                            radarSize: size.width * 0.85,
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactAvatar({
    required Map<String, dynamic> contact,
    required double radarSize,
  }) {
    final angle = contact['angle'] * (math.pi / 180);
    final distance = contact['distance'] as double;
    final radius = (radarSize / 2) * distance * 0.8;

    final x = radius * math.cos(angle - math.pi / 2);
    final y = radius * math.sin(angle - math.pi / 2);

    return Transform.translate(
      offset: Offset(x, y),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                contact['image'],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.person, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              contact['name'],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
            ),
          ],
        ),
        child: Icon(icon, color: Colors.grey.shade700),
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
            color: const Color(0xFF072446).withOpacity(0.15),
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
        break;
      case 3:
       AppRoutes.navigateAndReplace(context, AppRoutes.community);
        break;
    }
  }

  void _changeMapLayer() {
    // TODO: Cambiar entre diferentes estilos de mapa
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cambiar estilo de mapa (próximamente)')),
    );
  }

  void _centerOnUser() {
    _mapController.move(LatLng(_currentLat, _currentLng), 16);
  }
}

class RadarLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4A90D9).withOpacity(0.2)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 4);
      final x = radius * math.cos(angle);
      final y = radius * math.sin(angle);
      canvas.drawLine(center, Offset(center.dx + x, center.dy + y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}