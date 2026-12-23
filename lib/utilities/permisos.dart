import 'package:enrutador/utilities/preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class Permisos {
  static Future<bool> phone() async {
    var status = await Permission.phone.request();

    return switch (status) {
      PermissionStatus.denied ||
      PermissionStatus.restricted ||
      PermissionStatus.limited ||
      PermissionStatus.permanentlyDenied =>
        false,
      PermissionStatus.provisional || PermissionStatus.granted => true
    };
  }

  static Future<bool> camera() async {
    var status = await Permission.camera.request();
    if (status.isDenied ||
        status.isRestricted ||
        status.isLimited ||
        status.isPermanentlyDenied) {
      return false;
    }
    return true;
  }

  static Future<bool> determinePosition() async {
    bool serviceEnabled;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }
    var permission = await geolocation();

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }
    return true;
  }

  static Future<LocationPermission> geolocation() async {
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }
    return permission;
  }

  static LocationSettings location({bool? enableForegroundService}) {
// Definimos la configuración de alta precisión
    final useForeground = enableForegroundService ?? Preferences.tracking;
    LocationSettings locationSettings;

    if (defaultTargetPlatform == TargetPlatform.android) {
      locationSettings = AndroidSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 0,
          forceLocationManager: false,
          intervalDuration: const Duration(milliseconds: 1000),
          foregroundNotificationConfig: useForeground
              ? const ForegroundNotificationConfig(
                  notificationText:
                      "Enrutador está registrando tu ubicación en segundo plano.",
                  notificationTitle: "Tracking activo",
                  enableWakeLock: true,
                  setOngoing: true,
                )
              : null);
    } else if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      locationSettings = AppleSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          activityType: ActivityType.automotiveNavigation,
          distanceFilter: 0,
          pauseLocationUpdatesAutomatically: false,
          allowBackgroundLocationUpdates: useForeground,
          showBackgroundLocationIndicator: true);
    } else {
      locationSettings = const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation, distanceFilter: 0);
    }
    return locationSettings;
  }

  static Future<bool> notificacion() async {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    var result =
        (await androidImplementation?.requestNotificationsPermission()) ??
            false;
    return result;
  }

  static Future<bool> checkNotificacion() async {
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    var result =
        (await androidImplementation?.areNotificationsEnabled()) ?? false;
    return result;
  }

  static Future<void> permisosPoliticas() async {
    Preferences.contactos = await Permission.phone.isGranted;
    Preferences.camara = await Permission.camera.isGranted;
    var permission = await geolocation();
    Preferences.ubicacion = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
    Preferences.notificaciones = await checkNotificacion();
  }
}
