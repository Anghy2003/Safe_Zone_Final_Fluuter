import 'dart:ui';
import 'package:flutter/material.dart';

import '../models/contacto_emergencia.dart';
import '../routes/app_routes.dart';
import '../service/contacto_emergencia_service.dart';
import 'add_contact_screen.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  int _currentIndex = 1;
  final TextEditingController _searchController = TextEditingController();

  List<ContactoEmergencia> _contacts = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ContactoEmergencia> get _filteredContacts {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _contacts;

    return _contacts.where((c) {
      final nombre = c.nombre.toLowerCase();
      final telefono = c.telefono.toLowerCase();
      return nombre.contains(query) || telefono.contains(query);
    }).toList();
  }

  Future<void> _loadContacts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list =
          await ContactoEmergenciaService.getContactosUsuarioActual();
      setState(() {
        _contacts = list;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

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

              // Contenido principal (como la maqueta)
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Barra de búsqueda grande
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Buscar',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 16,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.grey.shade500,
                              size: 22,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Lista de contactos
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          bottom: 100 + bottomPadding,
                        ),
                        child: _buildContactsContent(),
                      ),
                    ),
                  ],
                ),
              ),

              // FAB azul como en el diseño
              Positioned(
                right: 25,
                bottom: 100 + bottomPadding,
                child: FloatingActionButton(
                  onPressed: _addContact,
                  backgroundColor: const Color(0xFF007BFF),
                  elevation: 4,
                  child: const Icon(Icons.add, color: Colors.white, size: 30),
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
          );
        },
      ),
    );
  }

  /// Contenido dentro del área de lista: loading / error / lista
  Widget _buildContactsContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Text(
          'Error: $_errorMessage',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.redAccent,
          ),
        ),
      );
    }

    final list = _filteredContacts;

    if (list.isEmpty) {
      return const Center(
        child: Text(
          "No hay contactos.\nPulsa + para agregar uno.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.black54,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        return _buildContactItem(list[index]);
      },
    );
  }

  /// Una tarjeta de contacto similar a la maqueta
  Widget _buildContactItem(ContactoEmergencia contact) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0xFF4FC3F7),
          child: Text(
            contact.nombre.isNotEmpty
                ? contact.nombre[0].toUpperCase()
                : '?',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        title: Text(
          contact.nombre,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          contact.telefono,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Colors.grey.shade400,
          size: 22,
        ),
        onTap: () => _openContactDetail(contact),  // 👈 aquí abrimos el recuadro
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
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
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
        // Ya estamos en Contactos
        break;
      case 2:
        AppRoutes.navigateAndReplace(context, AppRoutes.explore);
        break;
      case 3:
        AppRoutes.navigateAndReplace(context, AppRoutes.community);
        break;
    }
  }

  Future<void> _addContact() async {
    final contacto = await Navigator.push<ContactoEmergencia?>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddContactScreen(),
      ),
    );

    if (contacto != null) {
      setState(() {
        _contacts.add(contacto);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contacto guardado correctamente')),
      );
    }
  }

  /// ⬇️ Aquí mostramos el recuadro transparente con la info del contacto
  void _openContactDetail(ContactoEmergencia contact) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black45, // oscurece un poquito el fondo
      builder: (context) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.20),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // avatar arriba
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: const Color(0xFF4FC3F7),
                    child: Text(
                      contact.nombre.isNotEmpty
                          ? contact.nombre[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    contact.nombre,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    contact.telefono,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                  if (contact.relacion != null &&
                      contact.relacion!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Relación: ${contact.relacion}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cerrar',
                        style: TextStyle(
                          color: Color(0xFF007BFF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
