import 'dart:developer';

import 'package:enrutador/controllers/estado_controller.dart';
import 'package:enrutador/controllers/roles_controller.dart';
import 'package:enrutador/controllers/sql_generator.dart';
import 'package:enrutador/controllers/tipo_controller.dart';
import 'package:enrutador/controllers/usuario_controller.dart';
import 'package:enrutador/controllers/fireController/usuario_fire.dart';
import 'package:enrutador/controllers/zonas_controller.dart';
import 'package:enrutador/models/contacto_model.dart';
import 'package:enrutador/models/denue_model.dart';
import 'package:enrutador/models/estado_model.dart';
import 'package:enrutador/models/roles_model.dart';
import 'package:enrutador/models/tipos_model.dart';
import 'package:enrutador/models/usuario_model.dart';
import 'package:enrutador/utilities/preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

import '../models/referencia_model.dart';
import '../models/zona_model.dart';

class MainProvider with ChangeNotifier implements TickerProvider {
  late final AnimatedMapController animaMap;
  MainProvider() {
    animaMap = AnimatedMapController(
        vsync: this, duration: Durations.extralong2, curve: Curves.easeInOut);
  }
  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);

  bool _internet = false;
  bool get internet => _internet;
  set internet(bool valor) {
    if (_internet != valor) {
      _internet = valor;
      notifyListeners();
    }
  }

  List<DenueModel> _markDenue = [];
  List<DenueModel> get markDenue => _markDenue;
  set markDenue(List<DenueModel> valor) {
    _markDenue = valor;
    notifyListeners();
  }

  DenueModel? _deSelect;
  DenueModel? get DeSelect => _deSelect;
  set DeSelect(DenueModel? valor) {
    _deSelect = valor;
    notifyListeners();
  }

  List<RolesModel> _roles = [];
  List<RolesModel> get roles => _roles;
  set roles(List<RolesModel> valor) {
    _roles = valor;
    notifyListeners();
  }

  ReferenciaModelo? _selectReferencia;
  ReferenciaModelo? get selectRefencia => _selectReferencia;
  set selectRefencia(ReferenciaModelo? valor) {
    _selectReferencia = valor;
    notifyListeners();
  }

  Position? _local;
  Position? get local => _local;
  set local(Position? valor) {
    _local = valor;
    notifyListeners();
  }

  final PanelController slide = PanelController();

  ContactoModelo? _contacto;
  ContactoModelo? get contacto => _contacto;
  set contacto(ContactoModelo? valor) {
    _contacto = valor;
    notifyListeners();
  }

  AnimatedMarker? _marker;
  AnimatedMarker? get marker => _marker;
  set marker(AnimatedMarker? valor) {
    _marker = valor;
    notifyListeners();
  }

  String? _jsonPath;
  String? get jsonPath => _jsonPath;
  set jsonPath(String? valor) {
    _jsonPath = valor;
    notifyListeners();
  }

  List<TiposModelo> _tipos = [];
  List<TiposModelo> get tipos => _tipos;
  set tipos(List<TiposModelo> valor) {
    _tipos = valor;
    notifyListeners();
  }

  List<EstadoModel> _estados = [];
  List<EstadoModel> get estados => _estados;
  set estados(List<EstadoModel> valor) {
    _estados = valor;
    notifyListeners();
  }

  List<ZonasModel> _zonas = [];
  List<ZonasModel> get zonas => _zonas;
  set zonas(List<ZonasModel> valor) {
    _zonas = valor;
    notifyListeners();
  }

  bool _mapaReal = false;
  bool get mapaReal => _mapaReal;
  set mapaReal(bool valor) {
    _mapaReal = valor;
    notifyListeners();
  }

  bool _mapSeguir = false;
  bool get mapSeguir => _mapSeguir;
  set mapSeguir(bool valor) {
    _mapSeguir = valor;
    notifyListeners();
  }

  bool _cargaTotalFirstLog = false;
  bool get cargaTotalFirstLog => _cargaTotalFirstLog;
  set cargaTotalFirstLog(bool valor) {
    _cargaTotalFirstLog = valor;
    notifyListeners();
  }


  bool _cargaDatos = false;
  bool get cargaDatos => _cargaDatos;
  set cargaDatos(bool valor) {
    _cargaDatos = valor;
    notifyListeners();
  }

  int _cargaLenght = 0;
  int get cargaLenght => _cargaLenght;
  set cargaLenght(int valor) {
    _cargaLenght = valor;
    notifyListeners();
  }

  int _cargaProgress = 0;
  int get cargaProgress => _cargaProgress;
  set cargaProgress(int valor) {
    _cargaProgress = valor;
    notifyListeners();
  }

  bool _shareContacto = false;
  bool get shareContacto => _shareContacto;
  set shareContacto(bool valor) {
    _shareContacto = valor;
    notifyListeners();
  }

  bool _descargarZona = false;
  bool get descargarZona => _descargarZona;
  set descargarZona(bool valor) {
    _descargarZona = valor;
    notifyListeners();
  }

  List<LatLng> _zona = [];
  List<LatLng> get zona => _zona;
  set zona(List<LatLng> valor) {
    _zona = valor;
    notifyListeners();
  }

  UsuarioModel? _usuario;
  UsuarioModel? get usuario => _usuario;
  set usuario(UsuarioModel? valor) {
    _usuario = valor;
    notifyListeners();
  }

  List<LatLng> _latlongPrev = [];
  List<LatLng> get latlongPrev => _latlongPrev;
  set latlongPrev(List<LatLng> valor) {
    _latlongPrev = valor;
    notifyListeners();
  }

  //?Funciones

  Future<void> logeo() async {
    
    tipos = await TipoController.getItems();
    estados = await EstadoController.getItems();
    roles = await RolesController.getAll();
    zonas = await ZonasController.getAll();
    await SqlGenerator.aads();
    if (internet) {
      var temp = await UsuarioFire.getItem(
          table: "uuid", query: FirebaseAuth.instance.currentUser?.uid ?? "");
      usuario = temp;
      log("USUARIO: ${usuario?.toJson()}");
    } else {
      usuario = await UsuarioController.getItemUuid(
          FirebaseAuth.instance.currentUser?.uid ?? "");
      log("USUARIO: ${usuario?.toJson()}");
    }
    Preferences.empleadoIdVis = usuario?.empleadoId ?? "";
  }
}
