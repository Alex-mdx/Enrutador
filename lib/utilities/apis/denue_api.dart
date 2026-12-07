import 'dart:convert';
import 'dart:developer';
import 'package:enrutador/utilities/preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../models/denue_model.dart';

class DenueApi {
  static String token = dotenv.env['DENUE_TOKEN'] ?? '';

  /// Consulta el método Buscar de la API DENUE del INEGI.
  /// [condicion] es la palabra o frase a buscar (ej. "tienda", "abarrotes", "todos").
  /// [latitud] y [longitud] definen el punto central de búsqueda.
  /// [distancia] es el radio de búsqueda en metros (máximo 5000).
  static Future<List<DenueModel>> buscar(
      {required String condicion,
      required double latitud,
      required double longitud}) async {
    if (token.isEmpty) {
      debugPrint("DenueApi: El token de INEGI está vacío.");
      return [];
    }

    try {
      final condicionCodificada = Uri.encodeComponent(condicion.trim());
      final url = Uri.parse(
          "https://www.inegi.org.mx/app/api/denue/v1/consulta/Buscar/$condicionCodificada/$latitud,$longitud/${(Preferences.denueMax).toInt()}/$token");
      log("$url");
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => DenueModel.fromJson(e)).toList();
      } else {
        debugPrint("DenueApi error: ${response.statusCode} - ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("DenueApi excepción: $e");
      return [];
    }
  }
}
