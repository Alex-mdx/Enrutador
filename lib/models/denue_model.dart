class DenueModel {
  final String id;
  final String nombre;
  final String claseActividad;
  final String calle;
  final String numExterior;
  final String colonia;
  final String cp;
  final String ubicacion;
  final String telefono;
  final double latitud;
  final double longitud;

  DenueModel(
      {required this.id,
      required this.nombre,
      required this.claseActividad,
      required this.calle,
      required this.numExterior,
      required this.colonia,
      required this.cp,
      required this.ubicacion,
      required this.telefono,
      required this.latitud,
      required this.longitud});

  factory DenueModel.fromJson(Map<String, dynamic> json) => DenueModel(
      id: json["Id"]?.toString() ?? "",
      nombre: json["Nombre"]?.toString() ?? "",
      claseActividad: json["Clase_actividad"]?.toString() ?? "",
      calle: json["Calle"]?.toString() ?? "",
      numExterior: json["Num_Exterior"]?.toString() ?? "",
      colonia: json["Colonia"]?.toString() ?? "",
      cp: json["CP"]?.toString() ?? "",
      ubicacion: json["Ubicacion"]?.toString() ?? "",
      telefono: json["Telefono"]?.toString() ?? "",
      latitud: double.tryParse(json["Latitud"]?.toString() ?? "0") ?? 0.0,
      longitud: double.tryParse(json["Longitud"]?.toString() ?? "0") ?? 0.0);

  Map<String, dynamic> toJson() => {
        "Id": id,
        "Nombre": nombre,
        "Clase_actividad": claseActividad,
        "Calle": calle,
        "Num_Exterior": numExterior,
        "Colonia": colonia,
        "CP": cp,
        "Ubicacion": ubicacion,
        "Telefono": telefono,
        "Latitud": latitud.toString(),
        "Longitud": longitud.toString()
      };
}
