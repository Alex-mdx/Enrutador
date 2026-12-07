import 'dart:convert';
import 'package:enrutador/models/geo_names_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import '../../models/geo_postal_model.dart';

class GeoFun {
  static String get username => dotenv.env['GEONAMES_USERNAME'] ?? '';
  static Future<List<GeoPostalModel>> searchPostalCode(
      String postalCode, int? maxRows) async {
    try {
    var url = Uri.parse(
        "http://api.geonames.org/postalCodeSearchJSON?postalcode=$postalCode&maxRows=${maxRows ?? 6}&username=$username");
    var response = await http.get(url);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      List<GeoPostalModel> postalCodes = [];
      for (var element in data["postalCodes"]) {
        postalCodes.add(GeoPostalModel.fromJson(element));
      }
      return postalCodes;
    } else {
      debugPrint("postal: ${response.statusCode} - ${response.body}");
      return [];
    }
    } catch (e) {
      debugPrint("postal: $e");
      return [];
    } 
  }

  static Future<List<GeoNamesModel>> searchCity(
      String city, int? maxRows) async {
    try {
      var url = Uri.parse(
          "http://api.geonames.org/searchJSON?q=$city&maxRows=${maxRows ?? 6}&lang=es&username=$username");
      var response = await http.get(url);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        List<GeoNamesModel> names = [];
        for (var element in data["geonames"]) {
          names.add(GeoNamesModel.fromJson(element));
        }
        return names;
      } else {
        debugPrint("geoNames: ${response.statusCode} - ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("geoNames: $e");
      return [];
    }
  }

  static Future<List<GeoNamesModel>> searchPlaceByCoordenates(
      double lat, double lng, int maxRows) async {
    try {
      var url = Uri.parse(
          "http://api.geonames.org/findNearbyPlaceNameJSON?lat=${lat.toStringAsFixed(3)}&lng=${lng.toStringAsFixed(3)}&maxRows=$maxRows&username=$username");
      var response = await http.get(url);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        List<GeoNamesModel> names = [];
        for (var element in data["geonames"]) {
          names.add(GeoNamesModel.fromJson(element));
        }
        return names;
      } else {
        debugPrint("geoNamesPlace: ${response.statusCode} - ${response.body}");
        return [];
      }
    } catch (e) {
      debugPrint("geoNamesPlace: $e");
      return [];
    }
  }
}
