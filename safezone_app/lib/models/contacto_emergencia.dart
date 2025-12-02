// lib/models/contacto_emergencia.dart
class ContactoEmergencia {
  final int? id;
  final int usuarioId;        // id del usuario dueño del contacto
  final String nombre;
  final String telefono;
  final String? relacion;
  final int prioridad;
  final bool? activo;
  final DateTime? fechaAgregado;

  ContactoEmergencia({
    this.id,
    required this.usuarioId,
    required this.nombre,
    required this.telefono,
    this.relacion,
    this.prioridad = 1,
    this.activo,
    this.fechaAgregado,
  });

  /// 👀 LEE LO QUE DEVUELVE EL BACKEND
  /// Ejemplo:
  /// {
  ///   "id": 1,
  ///   "usuario": { "id": 3, ... },
  ///   "nombre": "Luis",
  ///   "telefono": "+593...",
  ///   ...
  /// }
  factory ContactoEmergencia.fromJson(Map<String, dynamic> json) {
    int parsedUsuarioId = 0;

    // Caso normal: viene el objeto usuario
    if (json['usuario'] is Map<String, dynamic>) {
      final u = json['usuario'] as Map<String, dynamic>;
      final idValue = u['id'];
      if (idValue is num) {
        parsedUsuarioId = idValue.toInt();
      }
    }
    // Por si acaso algún día solo envían usuarioId
    else if (json['usuarioId'] is num) {
      parsedUsuarioId = (json['usuarioId'] as num).toInt();
    }

    return ContactoEmergencia(
      id: (json['id'] as num?)?.toInt(),
      usuarioId: parsedUsuarioId,
      nombre: json['nombre'] ?? '',
      telefono: json['telefono'] ?? '',
      relacion: json['relacion'],
      prioridad: (json['prioridad'] as num?)?.toInt() ?? 1,
      activo: json['activo'] as bool?,
      fechaAgregado: json['fechaAgregado'] != null
          ? DateTime.tryParse(json['fechaAgregado'])
          : null,
    );
  }

  /// 🔹 JSON PARA CREAR (POST)
  /// Debe coincidir con lo que usaste en Swagger:
  /// {
  ///   "usuario": { "id": 3 },
  ///   "nombre": "...",
  ///   "telefono": "...",
  ///   "relacion": "...",
  ///   "prioridad": 1,
  ///   "activo": true
  /// }
  Map<String, dynamic> toJsonCreate() {
    return {
      "usuario": {
        "id": usuarioId,
      },
      "nombre": nombre,
      "telefono": telefono,
      if (relacion != null) "relacion": relacion,
      "prioridad": prioridad,
      "activo": activo ?? true,
    };
  }

  /// (Opcional, si quieres usarlo en otros lados)
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "usuario": {
        "id": usuarioId,
      },
      "nombre": nombre,
      "telefono": telefono,
      "relacion": relacion,
      "prioridad": prioridad,
      "activo": activo,
      "fechaAgregado": fechaAgregado?.toIso8601String(),
    };
  }
}
