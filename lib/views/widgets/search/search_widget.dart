import 'dart:developer';

import 'package:animated_hint_textfield/animated_hint_textfield.dart' as anim;
import 'package:enrutador/controllers/contacto_controller.dart';
import 'package:enrutador/models/geo_names_model.dart';
import 'package:enrutador/models/what_3_words_model.dart';
import 'package:enrutador/utilities/apis/denue_api.dart';
import 'package:enrutador/utilities/main_provider.dart';
import 'package:enrutador/utilities/map_fun.dart';
import 'package:enrutador/utilities/pluscode_fun.dart';
import 'package:enrutador/utilities/preferences.dart';
import 'package:enrutador/utilities/services/dialog_services.dart';
import 'package:enrutador/utilities/textos.dart';
import 'package:enrutador/utilities/theme/theme_app.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:enrutador/views/widgets/card_contacto_widget.dart';
import 'package:enrutador/views/widgets/list_geo_name.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:line_icons/line_icons.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:open_location_code/open_location_code.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import '../../../models/geo_postal_model.dart';
import '../../../utilities/apis/geo_api.dart';
import '../list_geo_postal.dart';
import 'row_filtro.dart';

class SearchWidget extends StatefulWidget {
  const SearchWidget({super.key});

  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  FocusNode foc = FocusNode();
  final TextEditingController buscarController = TextEditingController();
  List<What3WordsModel> w3wSuggest = [];
  List<GeoNamesModel> geoNamesSuggest = [];
  List<GeoPostalModel> geoPostalSuggest = [];
  bool buscar = false;

  @override
  void initState() {
    super.initState();
    buscarController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    buscarController.dispose();
    super.dispose();
  }

  Future<void> send(MainProvider provider) async {
    setState(() {
      buscar = true;
    });
    w3wSuggest.clear();
    geoPostalSuggest.clear();
    geoNamesSuggest.clear();

    try {
      var coordenadas = await PlusCodeFun.convert(buscarController.text,
          toShortFormat: false);
      log("${coordenadas}");
      var ps = PlusCodeFun.truncPlusCode(coordenadas);
      log("${ps.toJson()}");
      await MapFun.sendInitUri(
          provider: provider, lat: ps.latitude, lng: ps.longitude);
      return;
    } catch (e) {
      debugPrint("error: $e");
    }
    try {
      var newText = buscarController.text.removeAllWhitespace.split(",");
      var text = LatLng(double.parse(newText[0]), double.parse(newText[1]));
      var ps = PlusCodeFun.psCODE(text.latitude, text.longitude);
      var coordenadas = PlusCodeFun.truncPlusCode(ps);
      log("${coordenadas.toJson()}");
      await MapFun.sendInitUri(
          provider: provider,
          lat: coordenadas.latitude,
          lng: coordenadas.longitude);
      return;
    } catch (e) {
      debugPrint("error: $e");
    }
    if (buscarController.text.isNumericOnly) {
      debugPrint("postal");
      var geoPostal = await GeoFun.searchPostalCode(buscarController.text, null)
          .timeout(Duration(seconds: 3))
          .catchError((e) {
        debugPrint("error: $e");
        return <GeoPostalModel>[];
      });
      setState(() {
        geoPostalSuggest = geoPostal;
      });
    } else {
      debugPrint("geoNames");
      var geoNames = await GeoFun.searchCity(buscarController.text, null)
          .timeout(Duration(seconds: 3))
          .catchError((e) {
        debugPrint("error: $e");
        return <GeoNamesModel>[];
      });
      setState(() {
        geoNamesSuggest = geoNames;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MainProvider>(context);

    return Padding(
        padding: EdgeInsets.only(top: .5.h),
        child: Column(spacing: 0, children: [
          Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(borderRadius)),
                  boxShadow: [
                    BoxShadow(
                        color: ThemaMain.black.withAlpha(25),
                        blurRadius: 5,
                        offset: Offset(4, 4))
                  ]),
              width: 100.w,
              child: Column(children: [
                anim.AnimatedTextField(
                    animationType: anim.Animationtype.slideReversed,
                    animationDuration: Duration(seconds: 4),
                    style: TextStyle(fontSize: 16.sp),
                    focusNode: foc,
                    onTapOutside: (event) {
                      if (foc.hasFocus) {
                        foc.unfocus();
                      }
                    },
                    controller: buscarController,
                    onSubmitted: (value) async =>
                        await send(provider).whenComplete(() => setState(() {
                              buscar = false;
                            })),
                    decoration: InputDecoration(
                        fillColor: ThemaMain.second,
                        filled: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.vertical(
                                top: Radius.circular(borderRadius))),
                        suffixIcon:
                            buscarController.text.removeAllWhitespace.isNotEmpty
                                ? buscar
                                    ? LoadingAnimationWidget.inkDrop(
                                        color: ThemaMain.primary, size: 20.sp)
                                    : IconButton.filled(
                                        iconSize: 20.sp,
                                        onPressed: () async => await send(provider)
                                            .whenComplete(() => setState(() {
                                                  buscar = false;
                                                })),
                                        icon: Icon(Icons.send_rounded,
                                            color: ThemaMain.green))
                                : null,
                        prefixIcon: AnimatedCrossFade(
                            firstCurve: Curves.easeIn,
                            secondCurve: Curves.easeOut,
                            alignment: Alignment.center,
                            firstChild: IconButton(
                                iconSize: 22.sp,
                                onPressed: () {
                                  w3wSuggest.clear();
                                  geoPostalSuggest.clear();
                                  geoNamesSuggest.clear();
                                  setState(() {
                                    buscarController.clear();
                                    buscar = false;
                                  });
                                  if (foc.hasFocus) {
                                    foc.unfocus();
                                  }
                                },
                                icon: Icon(Icons.close_rounded,
                                    color: ThemaMain.red)),
                            secondChild: Padding(
                                padding: EdgeInsets.only(left: 2.w, top: 1.h),
                                child: Icon(Icons.search_rounded,
                                    size: 22.sp, color: ThemaMain.primary)),
                            crossFadeState:
                                buscarController.text.removeAllWhitespace.isNotEmpty ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                            duration: Durations.medium1),
                        contentPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h)),
                    hintTextStyle: TextStyle(fontSize: 15.sp, fontStyle: FontStyle.italic),
                    hintTexts: [
                      'Nombre ej: Maria, Angela, Ana',
                      'Telefono ej: 99X XXX XXXX',
                      'PlusCode ej: Codigo+Codigo',
                      'PlusCode Simple ej: Codigo, Ciudad, Estado, Pais',
                      'Coordenadas ej: 21.377300, -90.059438',
                      'Coordenadas Exa. ej: 21° 22\' 38.28", 90° 3\' 33.98"',
                      'Codigo Postal ej: 12345',
                      'Ciudad ej: Ciudad, Estado, Pais'
                    ]),
                SizedBox(
                    width: double.infinity,
                    child: Stack(alignment: Alignment.bottomLeft, children: [
                      Center(
                          child: RowFiltro(
                              tipos: Preferences.tipos,
                              estados: Preferences.status,
                              zonas: Preferences.zonas,
                              updateData: (tipo, estado, zona) {
                                setState(() {
                                  Preferences.tipos = tipo;
                                  Preferences.status = estado;
                                  Preferences.zonas = zona;
                                });
                              })),
                      if (buscarController.text != "")
                        IconButton.filledTonal(onLongPress: () => setState(() {
                          provider.markDenue = [];
                        }),
                            iconSize: 18.sp,
                            onPressed: () => Dialogs.showMorph(
                                title: "Consultar en DENUE",
                                description:
                                    "¿Desea encontrar establecimientos en tu zona?\nhaz configurado un radio de ${Preferences.denueMax / 1000}Km en radio",
                                loadingTitle: "Buscando...",
                                onAcceptPressed: (context) async {
                                  var tipo = await DenueApi.buscar(
                                      condicion: buscarController.text,
                                      latitud: provider.local?.latitude ?? 0,
                                      longitud: provider.local?.longitude ?? 0);
                                  provider.markDenue = tipo;
                                }),
                            icon: Icon(LineIcons.searchLocation,
                                color: ThemaMain.green))
                    ])),
                if (buscarController.text != "") w3wBuilder(provider)
              ]))
        ]));
  }

  Column w3wBuilder(MainProvider provider) {
    return Column(children: [
      Container(
          constraints: BoxConstraints(maxHeight: 20.h),
          child: Scrollbar(
              child: ListView.builder(
                  itemCount: w3wSuggest.isNotEmpty
                      ? w3wSuggest.length
                      : geoNamesSuggest.isNotEmpty
                          ? geoNamesSuggest.length
                          : geoPostalSuggest.length,
                  shrinkWrap: true,
                  padding: EdgeInsets.all(0),
                  itemBuilder: (context, index) {
                    if (geoPostalSuggest.isNotEmpty) {
                      final geoPostal = geoPostalSuggest[index];
                      return ListGeoPostal(model: geoPostal);
                    } else {
                      final geoName = geoNamesSuggest[index];
                      return ListGeoName(model: geoName);
                    }
                  }))),
      FutureBuilder(
          future: ContactoController.buscar(
              Textos.normalizar(buscarController.text),
              Preferences.contactosMax),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Container(
                  constraints: BoxConstraints(maxHeight: 30.h),
                  child: Scrollbar(
                      child: ListView.builder(
                          itemCount: snapshot.data!.length,
                          shrinkWrap: true,
                          padding: EdgeInsets.all(0),
                          itemBuilder: (context, index) {
                            final contacto = snapshot.data![index];
                            return CardContactoWidget(
                                entrada: buscarController.text,
                                contacto: contacto,
                                funContact: (p0) async {
                                  provider.animaMap.centerOnPoint(
                                      LatLng(
                                          contacto.latitud, contacto.longitud),
                                      zoom: 18);
                                  provider.mapSeguir = false;
                                  provider.contacto =
                                      await ContactoController.getItem(
                                          lat: contacto.latitud,
                                          lng: contacto.longitud,
                                          id: contacto.id);
                                  buscarController.clear();
                                  await provider.slide.open();
                                },
                                compartir: false,
                                naviPc: true,
                                selectedVisible: false,
                                selected: null,
                                onSelected: (p0) {});
                          })));
            } else if (snapshot.hasError) {
              return Text("${snapshot.error}");
            } else {
              return LinearProgressIndicator(color: ThemaMain.primary);
            }
          })
    ]);
  }
}
