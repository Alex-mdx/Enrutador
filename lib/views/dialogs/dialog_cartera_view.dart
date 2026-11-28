import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enrutador/controllers/cartera_controller.dart';
import 'package:enrutador/controllers/contacto_controller.dart';
import 'package:enrutador/controllers/fireController/cartera_fire.dart';
import 'package:enrutador/controllers/referencias_controller.dart';
import 'package:enrutador/models/contacto_model.dart';
import 'package:enrutador/models/referencia_model.dart';
import 'package:enrutador/utilities/services/dialog_services.dart';
import 'package:enrutador/utilities/services/navigation_services.dart';
import 'package:enrutador/utilities/textos.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:enrutador/views/widgets/extras/card_contacto_download.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:enrutador/models/cartera_model.dart';
import 'package:oktoast/oktoast.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';
import 'package:sizer/sizer.dart';
import 'package:badges/badges.dart' as bd;

import '../../utilities/camara_fun.dart';
import '../../utilities/main_provider.dart';
import '../widgets/extras/pin_widget.dart';

class DialogCarteraView extends StatefulWidget {
  final CarteraModel? cartera;
  final bool propio;
  const DialogCarteraView(
      {super.key, required this.cartera, this.propio = false});

  @override
  State<DialogCarteraView> createState() => _DialogCarteraViewState();
}

class _DialogCarteraViewState extends State<DialogCarteraView> {
  CarteraModel? cartera;
  bool cargandoArchivo = false;
  Map<String, dynamic>? datas;

  bool chargeCartera = false;

  bool cargaContacto = false;

  CarteraModel? carteraLocal;

  List<ContactoModelo> contactoLocal = [];
  List<ReferenciaModelo> refLocal = [];

  @override
  void initState() {
    super.initState();
    cartera = widget.cartera;
    if (widget.propio) {
      _cargarCarteraArchivo();
    }
  }

  Future<void> _cargarCarteraArchivo() async {
    setState(() => cargandoArchivo = true);
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/cartera.json');

      if (!await file.exists()) {
        log("No se encontró archivo de cartera");
        return;
      }

      final json =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      datas = json;

      final carteras = json["cartera"] as List<dynamic>?;
      final contactos = json["contactos"] as List<dynamic>?;
      final referencias = json["referencias"] as List<dynamic>?;

      log("${contactos?.length}");
      log("${referencias?.length}");

      if (mounted) {
        setState(() {
          carteraLocal = (carteras != null && carteras.isNotEmpty)
              ? CarteraModel.fromJson(carteras.first)
              : null;
          contactoLocal =
              contactos?.map((e) => ContactoModelo.fromJson(e)).toList() ?? [];
          refLocal =
              referencias?.map((e) => ReferenciaModelo.fromJson(e)).toList() ??
                  [];
        });
      }
      setState(() => cargandoArchivo = false);
    } catch (e) {
      log("Error al cargar cartera.json: $e");
    } finally {
      if (mounted) setState(() => cargandoArchivo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MainProvider>(context);
    return Dialog(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      AppBar(
          title: Text(
              "Cartera${kDebugMode ? "\n${cartera?.codigo} - ${contactoLocal.length}" : ""}"),
          actions: [
            if (cartera != null)
              OverflowBar(spacing: 0, children: [
                IconButton.filled(
                    onPressed: () => showDialog(
                        context: context,
                        builder: (context) => Dialog(
                            child: SizedBox(
                                height: 14.h,
                                child: PinWidget(
                                    pin: cartera!.codigo.toString(),
                                    lenght: 5,
                                    onCompleted: (p0) async {
                                      if (p0 == cartera?.codigo.toString()) {
                                        var temp = cartera?.copyWith(activo: 1);
                                        await CarteraController.update(temp!);
                                        showToast(
                                            "Cartera escaneada exitosamente");
                                        setState(() {
                                          cartera = temp;
                                        });
                                        Navigation.pop();
                                      } else {
                                        showToast(
                                            "Codigo ingresado incorrecto");
                                      }
                                    },
                                    error: true)))),
                    iconSize: 18.sp,
                    icon: Icon(Icons.pin, color: ThemaMain.second)),
                IconButton.filledTonal(
                    iconSize: 18.sp,
                    onPressed: () async {
                      String? result = await CamaraFun.scanQr();
                      if (result != null) {
                        if (result == cartera?.codigo.toString()) {
                          var temp = cartera?.copyWith(activo: 1);
                          showToast("Cartera escaneada exitosamente");
                          setState(() {
                            cartera = temp;
                          });
                          Navigation.pop();
                        } else {
                          showToast("Codigo ingresado incorrecto");
                        }
                      }
                    },
                    icon: Icon(Icons.photo_camera_rounded))
              ]),
            IconButton.filledTonal(
                iconSize: 20.sp,
                onPressed: () async {
                  try {
                    setState(() {
                      chargeCartera = true;
                    });
                    List<Filter> querys = [
                      Filter.and(
                          Filter("empleado_to",
                              isEqualTo: provider.usuario!.empleadoId!),
                          Filter("activo", isEqualTo: 0))
                    ];
                    var temp = (await CarteraFire.getItemPersonalizado(
                            filters: querys,
                            descending: true,
                            max: 1,
                            orderBy: "fecha_creado"))
                        .firstOrNull;
                    await _cargarCarteraArchivo();

                    if (temp != null) {
                      await CarteraController.update(temp);
                      setState(() {
                        cartera = temp;
                      });
                      showToast("Cartera actualizada exitosamente");
                    } else {
                      showToast("No se encontro ninguna cartera");
                    }
                    setState(() {
                      chargeCartera = false;
                    });
                  } catch (e) {
                    log(e.toString());
                    showToast("Error al obtener cartera");
                  } finally {
                    setState(() {
                      chargeCartera = false;
                    });
                  }
                },
                icon: chargeCartera
                    ? CircularProgressIndicator(
                        constraints:
                            BoxConstraints(maxHeight: 3.h, maxWidth: 3.h))
                    : Icon(Icons.refresh, color: ThemaMain.green))
          ]),
      Padding(
          padding: EdgeInsets.all(8.sp),
          child: Column(children: [
            (cartera == null || cartera?.activo == null) && !widget.propio
                ? Text("No se encontro ninguna cartera",
                    style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: ThemaMain.pink))
                : Padding(
                    padding: EdgeInsets.all(8.sp),
                    child: Column(children: [
                      bd.Badge(
                          badgeStyle: bd.BadgeStyle(
                              badgeColor: cartera?.uuid == carteraLocal?.uuid
                                  ? ThemaMain.green
                                  : ThemaMain.yellow),
                          onTap: () async {
                            if (cartera?.uuid == carteraLocal?.uuid) {
                              await Dialogs.showMorph(
                                  title: 'Refrescar cartera',
                                  description:
                                      'Se restablecera la cartera\nSe eliminara los datos locales de la cartera y se restablecera la vista para ingresar los datos desde 0',
                                  loadingTitle: 'Refrescando',
                                  onAcceptPressed: (context) async {
                                    await CarteraController.deleteItem(
                                        carteraLocal!.uuid);
                                    final directory =
                                        await getApplicationDocumentsDirectory();
                                    final file =
                                        File('${directory.path}/cartera.json');
                                    await file.delete();
                                    if (!await file.exists()) {
                                      log("No se encontró archivo de cartera");
                                      return;
                                    }
                                  });
                            } else {
                              showToast("No se encontro la cartera");
                            }
                          },
                          badgeContent: RiveAnimatedIcon(
                              riveIcon: carteraLocal == null
                                  ? RiveIcon.warning
                                  : RiveIcon.zap,
                              enableAbsorbPointer: true,
                              height: 18.sp,
                              width: 18.sp,
                              strokeWidth: 16.sp,
                              color: ThemaMain.primary),
                          badgeAnimation: const bd.BadgeAnimation.slide(),
                          showBadge: cartera!.activo != 0,
                          child: AnimatedContainer(
                              duration: Durations.medium1,
                              curve: Curves.easeInOut,
                              width: double.infinity,
                              constraints: BoxConstraints(
                                  maxHeight: cartera!.activo == 0 && !widget.propio
                                      ? 6.h
                                      : 45.h),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20.sp),
                                  color: cartera!.activo == 0 && !widget.propio
                                      ? ThemaMain.darkGrey
                                      : ThemaMain.background),
                              child: cartera?.activo == 1 || widget.propio
                                  ? GridView.builder(
                                      shrinkWrap: true,
                                      itemCount: cartera!.contactos.length,
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 5),
                                      itemBuilder: (context, index) {
                                        var item = cartera!.contactos[index];
                                        return CardContactoDownload(
                                            contact: item,
                                            contactoTemp: contactoLocal,
                                            refreshContactos: (p0) =>
                                                setState(() {
                                                  contactoLocal = p0;
                                                }),
                                            index: index,
                                            cargaContact: cargaContacto,
                                            findServidor: true,
                                            setCargaContact: (p0) =>
                                                setState(() {
                                                  cargaContacto = p0;
                                                }));
                                      })
                                  : InkWell(
                                      onTap: () => showToast(
                                          "Ingresa su codigo para visualizar los contactos"),
                                      child: Center(
                                          child: Text("Contactos bloqueados",
                                              style: TextStyle(
                                                  fontSize: 16.sp,
                                                  fontWeight: FontWeight.bold,
                                                  color: ThemaMain.second)))))),
                      Wrap(
                          runAlignment: WrapAlignment.spaceAround,
                          alignment: WrapAlignment.spaceAround,
                          children: [
                            Text(
                                "Creado: ${cartera!.empleadoBy == provider.usuario!.empleadoId ? "(Yo)" : cartera!.empleadoBy}",
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: cartera!.empleadoBy ==
                                            provider.usuario!.empleadoId
                                        ? FontWeight.w600
                                        : FontWeight.bold,
                                    color: ThemaMain.darkGrey)),
                            Text(
                                "Asignado: ${cartera!.empleadoTo == provider.usuario!.empleadoId ? "(Tu)" : cartera!.empleadoTo}",
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: cartera!.empleadoTo ==
                                            provider.usuario!.empleadoId
                                        ? FontWeight.w600
                                        : FontWeight.bold,
                                    color: ThemaMain.darkGrey)),
                            Text(
                                "Actualizado: ${Textos.fechaYMDHMS(fecha: cartera!.fechaActualizado)}",
                                style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.bold))
                          ]),
                      ElevatedButton.icon(
                          icon: Icon(Icons.save_alt,
                              color: contactoLocal.isNotEmpty
                                  ? ThemaMain.green
                                  : ThemaMain.yellow,
                              size: 22.sp),
                          onPressed: () async {
                            if (contactoLocal.isNotEmpty) {
                              await Dialogs.showMorph(
                                  title: "Importar Cartera",
                                  description:
                                      "¿Desea respaldar la cartera dentro de dispositivo?\nObtenga los contactos y referencias vinculadas",
                                  loadingTitle: "Guardando",
                                  onAcceptPressed: (context) async {
                                    for (var element in contactoLocal) {
                                      await ContactoController.update(element);
                                    }
                                    for (var element in refLocal) {
                                      await ReferenciasController.update(
                                          element);
                                    }
                                    showToast(
                                        "Se importo la cartera correctamente");
                                  });
                            } else {
                              showToast("No existen contactos que importar");
                            }
                          },
                          label: Text("Importar",
                              style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold)))
                    ]))
          ]))
    ]));
  }
}
