class UsuarioComunidad {
  final int? id;
  final String usuarioId;
  final int comunidadId;
  final String? estado; // activo, inactivo, pendiente
  final String? rolComunidad; // miembro, moderador
  final DateTime? fechaUnion;
  final String? aprobadoPorUid;

  UsuarioComunidad({
    this.id,
    required this.usuarioId,
    required this.comunidadId,
    this.estado,
    this.rolComunidad,
    this.fechaUnion,
    this.aprobadoPorUid,
  });

  factory UsuarioComunidad.fromJson(Map<String, dynamic> json) {
    return UsuarioComunidad(
      id: json['id'],
      usuarioId: json['usuarioId'],
      comunidadId: json['comunidadId'],
      estado: json['estado'],
      rolComunidad: json['rolComunidad'],
      fechaUnion: json['fechaUnion'] != null 
          ? DateTime.parse(json['fechaUnion']) 
          : null,
      aprobadoPorUid: json['aprobadoPorUid'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuarioId': usuarioId,
      'comunidadId': comunidadId,
      'estado': estado,
      'rolComunidad': rolComunidad,
      'fechaUnion': fechaUnion?.toIso8601String(),
      'aprobadoPorUid': aprobadoPorUid,
    };
  }
}