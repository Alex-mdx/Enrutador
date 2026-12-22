import 'dart:developer';
import 'dart:io';

import 'package:enrutador/controllers/contacto_controller.dart';
import 'package:enrutador/controllers/enrutar_controller.dart';
import 'package:enrutador/controllers/zonas_controller.dart';
import 'package:enrutador/models/contacto_model.dart';
import 'package:enrutador/models/denue_model.dart';
import 'package:enrutador/utilities/main_provider.dart';
import 'package:enrutador/utilities/services/dialog_services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:flutter_map_math/flutter_geo_math.dart';
import 'package:get/get.dart';
import 'package:oktoast/oktoast.dart';
import 'package:open_location_code/open_location_code.dart';
import 'package:sizer/sizer.dart';
import 'package:badges/badges.dart' as bd;
import '../models/enrutar_model.dart';
import '../models/zona_model.dart';
import 'pluscode_fun.dart';
import 'preferences.dart';
import 'theme/theme_color.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as toolkit;
import 'package:xml/xml.dart';

class MapFun {
  static Future<void> sendInitUri(
      {required MainProvider provider,
      required double lat,
      required double lng,
      int? index}) async {
    provider.mapSeguir = false;
    var dir = await ContactoController.getItem(lat: lat, lng: lng, id: index);
    await provider.animaMap.centerOnPoint(LatLng(lat, lng), zoom: 18);
    if (dir != null) {
      provider.contacto = dir;
      await provider.slide.open();
    } else {
      await touch(provider: provider, lat: lat, lng: lng);
    }
  }

  /// Genera un enlace universal de Google Maps a partir de un Plus Code.
  ///
  /// [plusCode] es obligatorio (ej. '2CF8+9V' o '76GJ2CF8+9V').
  /// [localidad] es opcional, pero necesario si el Plus Code es corto.
  static Uri generarLinkPlusCode(String plusCode, {String? localidad}) {
    final codigoLimpio = plusCode.trim();

    if (codigoLimpio.isEmpty) {
      throw ArgumentError('El Plus Code no puede estar vacío.');
    }

    // Combina el código con la localidad si se proporciona
    final ubicacionCompleta = (localidad != null && localidad.trim().isNotEmpty)
        ? '$codigoLimpio ${localidad.trim()}'
        : codigoLimpio;

    // Uri.https codifica automáticamente todos los parámetros de consulta
    return Uri.https('www.google.com', '/maps/search/',
        {'api': '1', 'query': ubicacionCompleta});
  }

/* void main() {
  // 1. Ejemplo con Plus Code corto + localidad
  final urlCorta = generarLinkPlusCode('2CF8+9V', localidad: 'Mérida, Yucatán');
  print(urlCorta.toString());
  // Salida: https://://google.com/maps/search/?api=1&query=2CF8%2B9V+M%C3%A9rida%2C+Yucat%C3%A1n

  // 2. Ejemplo con Plus Code global (sin localidad)
  final urlGlobal = generarLinkPlusCode('76GJ2CF8+9V');
  print(urlGlobal.toString());
  // Salida: https://://google.com/maps/search/?api=1&query=76GJ2CF8%2B9V
} */

  // Versión optimizada que devuelve solo el índice del punto más cercano
  static ContactoModelo? puntoMasCercano(
      double originLat, double originLon, List<ContactoModelo> points) {
    if (points.isEmpty) return null;

    ContactoModelo? nearest;
    double minDistance = double.infinity;

    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      double distance = calcularDistancia(
          lat1: originLat,
          lon1: originLon,
          lat2: point.latitud,
          lon2: point.longitud);

      if (distance < minDistance) {
        minDistance = distance;
        nearest = point;
      }
    }

    return nearest;
  }

  static double calcularDistancia(
      {required double lat1,
      required double lon1,
      required double lat2,
      required double lon2}) {
    final dist = FlutterMapMath.distanceBetween(lat1, lon1, lat2, lon2, '');
    return dist == 0 ? 0 : dist / 10;
  }

  static Future<void> ordenamiento(MainProvider provider) async {
    try {
      final items = await EnrutarController.getItems();
      if (items.isEmpty) return;

      if (Preferences.visitados) {
        final noVisitados =
            items.where((element) => element.visitado != 1).toList();
        final visitados =
            items.where((element) => element.visitado == 1).toList();

        // Proceso 1: Ordenar de manera independiente los no visitados (visitado = 0)
        await _ordenarGrupo(noVisitados, provider);

        // Proceso 2: Ordenar de manera independiente los visitados (visitado = 1)
        await _ordenarGrupo(visitados, provider);
      } else {
        await _ordenarGrupo(items, provider);
      }
    } catch (e) {
      debugPrint("Error en ordenamiento: $e");
    }
  }

  static Future<void> _ordenarGrupo(
      List<EnrutarModelo> items, MainProvider provider,
      {int startOrder = 1}) async {
    if (items.isEmpty) return;

    double currentLat = provider.local?.latitude ?? 0;
    double currentLng = provider.local?.longitude ?? 0;

    final List<EnrutarModelo> orderedList = [];
    final List<EnrutarModelo> unvisited = List.from(items);

    while (unvisited.isNotEmpty) {
      int bestIndex = 0;
      double minDistance = double.infinity;

      for (int i = 0; i < unvisited.length; i++) {
        final item = unvisited[i];
        final dist = calcularDistancia(
            lat1: currentLat,
            lon1: currentLng,
            lat2: item.buscar.latitud,
            lon2: item.buscar.longitud);

        if (dist < minDistance) {
          minDistance = dist;
          bestIndex = i;
        }
      }

      final nextItem = unvisited.removeAt(bestIndex);
      orderedList.add(nextItem);
      currentLat = nextItem.buscar.latitud;
      currentLng = nextItem.buscar.longitud;
    }

    for (int i = 0; i < orderedList.length; i++) {
      final enrutadorNew = orderedList[i].copyWith(orden: startOrder + i);
      await EnrutarController.update(enrutadorNew);
    }
  }

  static Future<void> touch(
      {required MainProvider provider,
      required double lat,
      required double lng}) async {
    provider.DeSelect = null;
    var pc = PlusCodeFun.psCODE(double.parse(lat.toStringAsFixed(7)),
        double.parse(lng.toStringAsFixed(7)));
    log(pc);
    var newlocation = PlusCodeFun.truncPlusCode(pc);
    log("${newlocation.toJson()}");
    provider.contacto = ContactoModelo(
        id: null,
        nombreCompleto: null,
        latitud: double.parse(newlocation.latitude.toStringAsFixed(7)),
        longitud: double.parse(newlocation.longitude.toStringAsFixed(7)),
        domicilio: null,
        fechaDomicilio: null,
        numero: null,
        numeroFecha: null,
        otroNumero: null,
        otroNumeroFecha: null,
        agendar: null,
        tipo: null,
        tipoFecha: null,
        estado: null,
        zonas: [],
        estadoFecha: null,
        foto: null,
        fotoFecha: null,
        fotoReferencia: null,
        fotoReferenciaFecha: null);
    provider.marker = AnimatedMarker(
        width: 21.sp,
        height: 21.sp,
        alignment: Alignment.topCenter,
        rotate: true,
        point: newlocation,
        builder: (context, animation) => InkWell(
            onLongPress: () {
              Clipboard.setData(ClipboardData(
                  text: "${newlocation.latitude},${newlocation.longitude}"));
              showToast("Se han copiado las coordenadas del marcador");
            },
            onTap: () async {
              provider.animaMap.centerOnPoint(newlocation, zoom: 18);
              if (!provider.descargarZona) {
                var zonas = await MapFun.checkPointWithZona(point: newlocation);
                provider.contacto = ContactoModelo(
                    id: null,
                    nombreCompleto: null,
                    latitud:
                        double.parse(newlocation.latitude.toStringAsFixed(7)),
                    longitud:
                        double.parse(newlocation.longitude.toStringAsFixed(7)),
                    pendiente: 1,
                    status: 1,
                    domicilio: null,
                    zonas: zonas.map((e) => e.id!).toList(),
                    fechaDomicilio: null,
                    numero: null,
                    numeroFecha: null,
                    otroNumero: null,
                    otroNumeroFecha: null,
                    agendar: null,
                    tipo: null,
                    creado: DateTime.now(),
                    tipoFecha: null,
                    estado: null,
                    estadoFecha: null,
                    empleadoId: provider.usuario!.empleadoId,
                    foto: null,
                    fotoFecha: null,
                    fotoReferencia: null,
                    fotoReferenciaFecha: null);
                await provider.slide.open();
              }
            },
            child: Stack(alignment: Alignment.center, children: [
              Image.asset("assets/mark_point2.png"),
              Padding(
                  padding: EdgeInsets.only(bottom: 7.sp),
                  child: Icon(
                      size: 20.sp,
                      Icons.add_circle,
                      color: provider.descargarZona
                          ? ThemaMain.green
                          : ThemaMain.red))
            ])));
  }

  static Marker touchDenue(
      {required MainProvider provider, required DenueModel denue}) {
    final newlocation = LatLng(denue.latitud, denue.longitud);

    return Marker(
        width: 21.sp,
        height: 21.sp,
        alignment: Alignment.topCenter,
        point: newlocation,
        rotate: true,
        child: GestureDetector(
            onLongPress: () {
              Clipboard.setData(ClipboardData(
                  text: "${newlocation.latitude},${newlocation.longitude}"));
              showToast("Se han copiado las coordenadas del marcador");
            },
            onTap: () {
              provider.contacto = ContactoModelo(
                  id: null,
                  nombreCompleto: null,
                  latitud:
                      double.parse(newlocation.latitude.toStringAsFixed(7)),
                  longitud:
                      double.parse(newlocation.longitude.toStringAsFixed(7)),
                  domicilio: null,
                  fechaDomicilio: null,
                  numero: null,
                  numeroFecha: null,
                  otroNumero: null,
                  otroNumeroFecha: null,
                  agendar: null,
                  tipo: null,
                  tipoFecha: null,
                  estado: null,
                  zonas: [],
                  estadoFecha: null,
                  foto: null,
                  fotoFecha: null,
                  fotoReferencia: null,
                  fotoReferenciaFecha: null);
              provider.animaMap.centerOnPoint(newlocation, zoom: 18);
              if (!provider.descargarZona) {
                provider.DeSelect = denue;
                provider.slide.open();
              }
            },
            child: Stack(alignment: Alignment.center, children: [
              Image.asset("assets/mark_point2.png"),
              Padding(
                  padding: EdgeInsets.only(bottom: 7.sp),
                  child: Icon(Icons.adjust_outlined,
                      size: 19.sp, color: ThemaMain.green))
            ])));
  }

  static Marker marcadores(
      MainProvider provider, ContactoModelo e, double? zoom) {
    var tocable = (provider.contacto?.latitud == e.latitud &&
        provider.contacto?.longitud == e.longitud);
    return Marker(
        key: ValueKey(e.id),
        width: tocable ? 23.sp : 18.sp,
        height: tocable ? 23.sp : 18.sp,
        rotate: true,
        alignment: tocable ? Alignment.topCenter : Alignment.center,
        point: LatLng(e.latitud, e.longitud),
        child: !tocable && zoom! < Preferences.zoomMark
            ? Icon(Icons.circle,
                color: provider.tipos
                    .firstWhereOrNull((element) => element.id == e.tipo)
                    ?.color,
                size: (zoom - 1)
                    .clamp(
                        6,
                        (Preferences.zoomMark - 1) < 6
                            ? 6
                            : (Preferences.zoomMark - 1))
                    .sp)
            : InkWell(
                onLongPress: () async => Dialogs.showMorph(
                    title: "Eliminar",
                    description:
                        "¿Esta seguro de eliminar este punteo?\nSe no habra manera de recuperar este dato",
                    loadingTitle: "Eliminando",
                    onAcceptPressed: (context) async {
                      await ContactoController.deleteItemByltlng(
                          lat: e.latitud, lng: e.longitud);
                      provider.contacto = null;
                    }),
                onTap: () async {
                  try {
                    provider.animaMap
                        .centerOnPoint(LatLng(e.latitud, e.longitud), zoom: 18);
                    provider.contacto = await ContactoController.getItem(
                        lat: e.latitud, lng: e.longitud, id: e.id);
                  } catch (err) {
                    debugPrint("$err");
                    showToast("No se pudo obtener sus fotos, intente de nuevo");
                  }

                  await provider.slide.open();
                },
                child: bd.Badge(
                    position: bd.BadgePosition.topEnd(top: -6, end: -5),
                    badgeStyle: bd.BadgeStyle(
                        badgeColor: Colors.black, shape: bd.BadgeShape.twitter),
                    showBadge: ((zoom ?? 1) > Preferences.zoomMark + 1) &&
                        (e.estado != null && (e.estado ?? -1) != -1),
                    badgeAnimation: bd.BadgeAnimation.slide(),
                    badgeContent: Icon(Icons.circle,
                        color: provider.estados
                            .firstWhereOrNull(
                                (element) => element.id == e.estado)
                            ?.color,
                        size: tocable ? 12.sp : 10.sp),
                    child: Stack(
                        fit: StackFit.expand,
                        alignment: Alignment.center,
                        children: [
                          Image.asset(tocable
                              ? "assets/mark_point2.png"
                              : "assets/mark_point.png"),
                          Padding(
                              padding:
                                  EdgeInsets.only(bottom: tocable ? 7.sp : 0),
                              child: Icon(
                                  provider.tipos
                                          .firstWhereOrNull(
                                              (element) => element.id == e.tipo)
                                          ?.icon ??
                                      Icons.person,
                                  size: tocable ? 20.sp : 16.sp,
                                  color: provider.tipos
                                          .firstWhereOrNull(
                                              (element) => element.id == e.tipo)
                                          ?.color ??
                                      ThemaMain.primary))
                        ]))));
  }

  static Future<bool> inPoly(
      {required LatLng point, required List<LatLng> puntos}) async {
    final polygonForMath =
        puntos.map((p) => toolkit.LatLng(p.latitude, p.longitude)).toList();

    final pointForMath = toolkit.LatLng(point.latitude, point.longitude);

    final bool isInside = toolkit.PolygonUtil.containsLocation(
        pointForMath, polygonForMath, false);
    return isInside;
  }

  static Future<List<ZonasModel>> checkPointWithZona(
      {required LatLng point}) async {
    var zonasSQl = await ZonasController.getAll();
    log("${zonasSQl.length} - ${point.latitude} - ${point.longitude}");
    if (zonasSQl.isEmpty) {
      debugPrint("no existen zonas");
      return [];
    }
    List<ZonasModel> zonas = [];
    for (var zona in zonasSQl) {
      for (var e in zona.latlongs) {
        List<LatLng> lats = [];
        for (var punto in e) {
          var newE = punto.replaceAll("(", "").replaceAll(")", "");
          lats.add(LatLng(double.parse(newE.split(",")[0]),
              double.parse(newE.split(",")[1])));
        }
        final bool inside = await inPoly(point: point, puntos: lats);
        log("${zona.nombre} $inside\n${lats.map((e) => e.latitude).toList()}, ${lats.map((e) => e.longitude).toList()}");
        if (inside && !zonas.contains(zona)) {
          zonas.add(zona);
        }
      }
    }

    return zonas;
  }

  /// Parsea un archivo KML (.kml) desde su ruta en el dispositivo.
  static Future<List<Map<String, dynamic>>> parsearKml(File file) async {
    try {
      final kmlContent = await file.readAsString();
      return parsearKmlContenido(kmlContent);
    } catch (e) {
      log("Error al leer el archivo KML: $e");
      return [];
    }
  }

  /// Parsea el contenido en texto del KML usando el parser XML oficial y extrae nombre, descripción y coordenadas únicamente de los Placemark.
  static List<Map<String, dynamic>> parsearKmlContenido(String kmlContent) {
    final List<Map<String, dynamic>> resultados = [];

    try {
      final document = XmlDocument.parse(kmlContent);
      // Obtiene únicamente las etiquetas <Placemark>
      final placemarks = document.findAllElements('Placemark');

      for (final placemark in placemarks) {
        // Busca exclusivamente dentro de este Placemark
        final nombre =
            placemark.findElements('name').firstOrNull?.innerText.trim() ?? '';
        final descripcion = placemark
                .findElements('description')
                .firstOrNull
                ?.innerText
                .trim() ??
            '';

        // Coordenadas directamente dentro del Point de este Placemark
        final coordsRaw = placemark
                .findAllElements('coordinates')
                .firstOrNull
                ?.innerText
                .trim() ??
            '';

        LatLng? coordenada;
        if (coordsRaw.isNotEmpty) {
          final partes = coordsRaw.split(',');
          if (partes.length >= 2) {
            // En KML el orden es longitud, latitud, altitud
            final lng = double.tryParse(partes[0].trim());
            final lat = double.tryParse(partes[1].trim());
            if (lat != null && lng != null) {
              coordenada = LatLng(lat, lng);
            }
          }
        }

        resultados.add({
          'nombre': nombre,
          'descripcion': descripcion,
          'coordenadas': coordenada
        });
      }
    } catch (e) {
      log("Error al parsear KML: $e");
    }

    return resultados;
  }
}
