import 'package:cloud_firestore/cloud_firestore.dart';

import '../utilities/textos.dart';

class TrackingModel {
  final String empleadoId;
  final double lat;
  final double long;
  final DateTime? time;

  TrackingModel(
      {required this.empleadoId,
      required this.lat,
      required this.long,
      this.time});

  TrackingModel copyWith(
          {String? empleadoId, double? lat, double? long, DateTime? time}) =>
      TrackingModel(
          empleadoId: empleadoId ?? this.empleadoId,
          lat: lat ?? this.lat,
          long: long ?? this.long,
          time: time ?? this.time);

  factory TrackingModel.fromJson(Map<String, dynamic> json) => TrackingModel(
      empleadoId: json["empleado_id"],
      lat: double.tryParse(json["latitud"]?.toString() ?? "0") ?? 0.0,
      long: double.tryParse(json["longitud"]?.toString() ?? "0") ?? 0.0,
      time: Textos.parseoDateFire(json["time"]) ?? DateTime.timestamp());

  Map<String, dynamic> toFire() => {
        "empleado_id": empleadoId,
        "lat": lat,
        "long": long,
        "time": time == null ? null : Timestamp.fromDate(time!)
      };

  Map<String, dynamic> toJson() => {
        "empleado_id": empleadoId,
        "lat": lat.toString(),
        "long": long.toString(),
        "time": time!.toIso8601String()
      };
}
