// lib/models/usuario.dart
class Usuario {
  final int? id;
  final String nombre;
  final String? apellido;
  final String email;
  final String? telefono;
  final String? passwordHash;  // Solo se usa en Flutter, backend no debe devolverlo
  final String? fotoUrl;
  final DateTime? fechaRegistro;
  final bool? activo;

  Usuario({
    this.id,
    required this.nombre,
    this.apellido,
    required this.email,
    this.telefono,
    this.passwordHash,
    this.fotoUrl,
    this.fechaRegistro,
    this.activo,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombre: json['nombre'],
      apellido: json['apellido'],
      email: json['email'],
      telefono: json['telefono'],
      passwordHash: json['passwordHash'], // si backend no lo envía, queda null
      fotoUrl: json['fotoUrl'],
      fechaRegistro: json['fechaRegistro'] != null
          ? DateTime.parse(json['fechaRegistro'])
          : null,
      activo: json['activo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'passwordHash': passwordHash,
      'fotoUrl': fotoUrl,
      if (fechaRegistro != null)
        'fechaRegistro': fechaRegistro!.toIso8601String(),
      'activo': activo ?? true,
    };
  }

  Map<String, dynamic> toJsonRegistro(String password) {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'passwordHash': password, // El backend lo encripta
      'fotoUrl': fotoUrl,
      'activo': true,
    };
  }
}
