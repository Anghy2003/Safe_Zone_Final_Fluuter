class ContactoEmergencia {
  final int? id;
  final int usuarioId;          // 👈 int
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

  factory ContactoEmergencia.fromJson(Map<String, dynamic> json) {
    return ContactoEmergencia(
      id: json['id'] as int?,
      usuarioId: (json['usuario'] != null ? json['usuario']['id'] : null) as int,
      nombre: (json['nombre'] ?? '') as String,
      telefono: (json['telefono'] ?? '') as String,
      relacion: json['relacion'] as String?,
      prioridad: (json['prioridad'] ?? 1) as int,
      activo: json['activo'] as bool?,
      fechaAgregado: json['fechaAgregado'] != null
          ? DateTime.parse(json['fechaAgregado'])
          : null,
    );
  }

  /// JSON completo (por si alguna vez lo necesitas)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'usuario': {'id': usuarioId},
      'nombre': nombre,
      'telefono': telefono,
      'relacion': relacion,
      'prioridad': prioridad,
      'activo': activo,
      if (fechaAgregado != null)
        'fechaAgregado': fechaAgregado!.toIso8601String(),
    };
  }

  /// 👇 JSON SOLO PARA CREAR (lo que va en el POST)
  Map<String, dynamic> toJsonCreate() {
    return {
      'usuario': {'id': usuarioId},
      'nombre': nombre,
      'telefono': telefono,
      if (relacion != null && relacion!.isNotEmpty) 'relacion': relacion,
      'prioridad': prioridad,
      'activo': true,
      // NO mandamos id ni fechaAgregado; el backend los pone
    };
  }
}
