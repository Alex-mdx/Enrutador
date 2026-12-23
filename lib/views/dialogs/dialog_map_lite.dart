import 'package:enrutador/models/nota_model.dart';
import 'package:enrutador/models/tracking_model.dart';
import 'package:enrutador/utilities/main_provider.dart';
import 'package:enrutador/utilities/map_fun.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

class DialogMapLite extends StatefulWidget {
  final List<LatLng> latlongPrev;
  final Function(List<LatLng>?)? onPress;
  final String title;
  final String labelAgregar;
  final String labelRemover;
  final String labelConfirmar;
  final VoidCallback? onAgregar;
  final VoidCallback? onRemover;
  final List<TrackingModel>? trackings;
  final List<NotaModel>? notas;

  const DialogMapLite({
    super.key,
    required this.latlongPrev,
    this.onPress,
    this.title = "Ubicación",
    this.labelAgregar = "Agregar",
    this.labelRemover = "Remover",
    this.labelConfirmar = "Ingresar",
    this.onAgregar,
    this.onRemover,
    this.trackings,
    this.notas,
  });

  @override
  State<DialogMapLite> createState() => _DialogMapLiteState();
}

class _DialogMapLiteState extends State<DialogMapLite> {
  late List<LatLng> latLongs;
  late List<TrackingModel> sortedTrackings;
  late List<LatLng> trackingPoints;
  late List<_NotaTrackingMarker> notaMarkers;
  LatLng? currentPoint;

  @override
  void initState() {
    super.initState();
    latLongs = widget.latlongPrev;
    _initTrackingAndNotas();
  }

  void _initTrackingAndNotas() {
    final rawTrackings = widget.trackings ?? [];
    sortedTrackings = List<TrackingModel>.from(rawTrackings)
      ..sort((a, b) {
        if (a.time == null && b.time == null) return 0;
        if (a.time == null) return 1;
        if (b.time == null) return -1;
        return a.time!.compareTo(b.time!);
      });
    trackingPoints =
        sortedTrackings.map((t) => LatLng(t.lat, t.long)).toList();
    notaMarkers = _matchNotasToTrackings(sortedTrackings, widget.notas ?? []);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<_NotaTrackingMarker> _matchNotasToTrackings(
      List<TrackingModel> trackings, List<NotaModel> notas) {
    final datedTrackings = trackings.where((t) => t.time != null).toList();
    if (datedTrackings.isEmpty || notas.isEmpty) return [];

    final minTime = datedTrackings.first.time!;
    final maxTime = datedTrackings.last.time!;
    final matched = <_NotaTrackingMarker>[];

    for (final nota in notas) {
      final fechaNota = nota.creado;
      final inRange =
          !fechaNota.isBefore(minTime) && !fechaNota.isAfter(maxTime);
      final sameDayAsRange = _isSameDay(fechaNota, minTime) ||
          _isSameDay(fechaNota, maxTime) ||
          datedTrackings.any((t) => _isSameDay(fechaNota, t.time!));

      if (!inRange && !sameDayAsRange) continue;

      TrackingModel closest = datedTrackings.first;
      int minDiff =
          (fechaNota.difference(closest.time!).inSeconds).abs();

      for (final t in datedTrackings.skip(1)) {
        final diff = (fechaNota.difference(t.time!).inSeconds).abs();
        if (diff < minDiff) {
          minDiff = diff;
          closest = t;
        }
      }

      matched.add(_NotaTrackingMarker(
        nota: nota,
        point: LatLng(closest.lat, closest.long),
        trackingTime: closest.time!,
      ));
    }

    return matched;
  }

  List<LatLng> get _cameraCoordinates => [...latLongs, ...trackingPoints];

  void _showNotaDialog(_NotaTrackingMarker item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Nota en ruta"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.nota.descripcion),
            SizedBox(height: 1.h),
            Text(
              "Nota: ${item.nota.creado.toLocal().toString().split('.').first}",
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),
            Text(
              "Trackeo: ${item.trackingTime.toLocal().toString().split('.').first}",
              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MainProvider>(context);
    final coords = _cameraCoordinates;

    return Dialog(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      AppBar(title: Text(widget.title, style: TextStyle(fontSize: 16.sp))),
      SizedBox(
          height: 50.h,
          child: FlutterMap(
              options: MapOptions(
                  initialCameraFit: coords.isNotEmpty
                      ? CameraFit.coordinates(
                          coordinates: coords,
                          maxZoom: 18,
                          minZoom: 10,
                          padding: EdgeInsets.all(15.sp))
                      : null,
                  onTap: (tapPosition, point) => MapFun.touch(
                      provider: provider,
                      lat: point.latitude,
                      lng: point.longitude),
                  keepAlive: true,
                  initialZoom: 16,
                  minZoom: 10,
                  maxZoom: 20,
                  initialCenter: coords.isNotEmpty
                      ? coords.first
                      : LatLng(provider.local?.latitude ?? 0,
                          provider.local?.longitude ?? 0)),
              children: [
                TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.enrutador',
                    errorTileCallback: (tile, error, stackTrace) =>
                        const SizedBox()),
                PolylineLayer(polylines: [
                  if (latLongs.isNotEmpty)
                    Polyline(
                        points: [
                          ...latLongs,
                          if (latLongs.length >= 3) latLongs.first
                        ],
                        color: ThemaMain.primary,
                        strokeWidth: 7.sp,
                        borderColor: ThemaMain.darkBlue),
                  if (trackingPoints.length >= 2)
                    Polyline(
                        points: trackingPoints,
                        color: ThemaMain.green,
                        strokeWidth: 6.sp,
                        borderColor: ThemaMain.darkBlue),
                ]),
                if (notaMarkers.isNotEmpty)
                  AnimatedMarkerLayer(
                      markers: notaMarkers
                          .map((item) => AnimatedMarker(
                              point: item.point,
                              builder: (context, animation) => Tooltip(
                                  message: item.nota.descripcion,
                                  child: InkWell(
                                      onTap: () => _showNotaDialog(item),
                                      child: Icon(Icons.location_on,
                                          size: 20.sp,
                                          color: ThemaMain.red)))))
                          .toList()),
                AnimatedMarkerLayer(
                    markers: latLongs
                        .map((e) => AnimatedMarker(
                            point: e,
                            builder: (context, animation) => InkWell(
                                onTap: () {
                                  setState(() {
                                    currentPoint = e;
                                  });
                                },
                                child: Icon(Icons.circle,
                                    size: currentPoint == e ? 17.sp : 15.sp,
                                    color: currentPoint == e
                                        ? ThemaMain.green
                                        : ThemaMain.darkBlue))))
                        .toList()),
                if (provider.marker != null)
                  AnimatedMarkerLayer(
                      alignment: Alignment.center, markers: [provider.marker!]),
              ])),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        if (provider.marker != null)
          ElevatedButton.icon(
              onPressed: () {
                if (widget.onAgregar != null) {
                  widget.onAgregar!();
                } else {
                  setState(() {
                    latLongs.add(provider.marker!.point);
                    provider.marker = null;
                  });
                }
              },
              icon: Icon(Icons.add, size: 18.sp, color: ThemaMain.green),
              label:
                  Text(widget.labelAgregar, style: TextStyle(fontSize: 15.sp))),
        if (currentPoint != null)
          ElevatedButton.icon(
              onPressed: () {
                if (widget.onRemover != null) {
                  widget.onRemover!();
                } else {
                  setState(() {
                    latLongs.remove(currentPoint);
                    currentPoint = null;
                  });
                }
              },
              icon: Icon(Icons.remove, size: 18.sp, color: ThemaMain.red),
              label:
                  Text(widget.labelRemover, style: TextStyle(fontSize: 15.sp))),
        ElevatedButton.icon(
            onPressed: () {
              if (widget.onPress != null) {
                widget.onPress!(latLongs);
              }
              Navigator.pop(context);
            },
            icon: Icon(Icons.check, size: 20.sp, color: ThemaMain.primary),
            label: Text(widget.labelConfirmar,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)))
      ])
    ]));
  }
}

class _NotaTrackingMarker {
  final NotaModel nota;
  final LatLng point;
  final DateTime trackingTime;

  _NotaTrackingMarker({
    required this.nota,
    required this.point,
    required this.trackingTime,
  });
}
