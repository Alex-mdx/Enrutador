import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

class CarteraModel {
  final int codigo;
  final String uuid;
  final String empleadoBy;
  final String empleadoTo;
  final int activo;
  final DateTime fechaCreado;
  final DateTime fechaActualizado;
  final List<String> contactos;

  CarteraModel(
      {required this.codigo,
      required this.uuid,
      required this.empleadoBy,
      required this.empleadoTo,
      required this.activo,
      required this.fechaCreado,
      required this.fechaActualizado,
      required this.contactos});

  CarteraModel copyWith(
          {int? codigo,
          String? uuid,
          String? empleadoBy,
          String? empleadoTo,
          int? activo,
          DateTime? fechaCreado,
          DateTime? fechaActualizado,
          List<String>? contactos}) =>
      CarteraModel(
          codigo: codigo ?? this.codigo,
          uuid: uuid ?? this.uuid,
          empleadoBy: empleadoBy ?? this.empleadoBy,
          empleadoTo: empleadoTo ?? this.empleadoTo,
          activo: activo ?? this.activo,
          fechaCreado: fechaCreado ?? this.fechaCreado,
          fechaActualizado: fechaActualizado ?? this.fechaActualizado,
          contactos: contactos ?? this.contactos);

  factory CarteraModel.fromJson(Map<String, dynamic> json) => CarteraModel(
      codigo: json["codigo"],
      uuid: json["uuid"],
      empleadoBy: json["empleado_by"],
      empleadoTo: json["empleado_to"],
      activo: json["activo"],
      fechaCreado: DateTime.parse(json["fecha_creado"]),
      fechaActualizado: DateTime.parse(json["fecha_actualizado"]),
      contactos: parseContactos(json["contactos"]));

  Map<String, dynamic> toJson() => {
        "codigo": codigo,
        "uuid": uuid,
        "empleado_by": empleadoBy,
        "empleado_to": empleadoTo,
        "activo": activo,
        "fecha_creado": fechaCreado.toIso8601String(),
        "fecha_actualizado": fechaActualizado.toIso8601String(),
        "contactos": jsonEncode(contactos)
      };

  Map<String, dynamic> toFirestore() => {
        "codigo": codigo,
        "uuid": uuid,
        "empleado_by": empleadoBy,
        "empleado_to": empleadoTo,
        "activo": activo,
        "fecha_creado": Timestamp.fromDate(fechaCreado),
        "fecha_actualizado": Timestamp.fromDate(fechaActualizado),
        "contactos": contactos
      };
}

List<String> parseContactos(dynamic raw) {
  if (raw == null) return [];
  if (raw is List) {
    return raw.map((e) => e.toString()).toList();
  }
  if (raw is String) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
  }
  return [];
}
