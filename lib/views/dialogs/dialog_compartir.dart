import 'dart:convert';

import 'package:enrutador/models/contacto_model.dart';
import 'package:enrutador/utilities/camara_fun.dart';
import 'package:enrutador/utilities/map_fun.dart';
import 'package:enrutador/utilities/pluscode_fun.dart';
import 'package:enrutador/utilities/preferences.dart';
import 'package:enrutador/utilities/services/navigation_services.dart';
import 'package:enrutador/utilities/share_fun.dart';
import 'package:enrutador/views/widgets/sliding_cards/tarjeta_contacto_detalle.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oktoast/oktoast.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:widgets_to_image/widgets_to_image.dart';
import '../../utilities/theme/theme_color.dart';

class DialogCompartir extends StatelessWidget {
  final ContactoModelo contacto;
  const DialogCompartir({super.key, required this.contacto});

  @override
  Widget build(BuildContext context) {
    return Dialog(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text("Opciones al compartir",
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
      Wrap(
          runAlignment: WrapAlignment.spaceAround,
          alignment: WrapAlignment.center,
          children: [
            Card(
                child: Column(children: [
              IconButton(
                  onPressed: () async {
                    String text = "";
                    List<XFile>? files;
                    if (Preferences.shareText.contains("foto") &&
                        contacto.foto != null &&
                        contacto.foto!.trim().isNotEmpty) {
                      try {
                        final bytes = base64Decode(contacto.foto!);
                        files = [
                          ...files ?? [],
                          XFile.fromData(bytes,
                              name: "${contacto.nombreCompleto}_foto.png",
                              mimeType: "image/png")
                        ];
                      } catch (_) {}
                    }
                    if (Preferences.shareText.contains("foto_referencia") &&
                        contacto.fotoReferencia != null &&
                        contacto.fotoReferencia!.trim().isNotEmpty) {
                      try {
                        final bytes = base64Decode(contacto.fotoReferencia!);
                        files = [
                          ...files ?? [],
                          XFile.fromData(bytes,
                              name: "${contacto.nombreCompleto}_referencia.png",
                              mimeType: "image/png")
                        ];
                      } catch (_) {}
                    }

                    text = Preferences.genUrl
                        ? "${MapFun.generarLinkPlusCode(PlusCodeFun.psCODE(contacto.latitud, contacto.longitud)).toString()}\n"
                        : "";
                    text += contacto
                        .toJson()
                        .entries
                        .where((element) =>
                            !element.key.toLowerCase().contains("fecha") &&
                            !element.key.toLowerCase().contains("empleado") &&
                            (Preferences.shareText.contains(element.key)) &&
                            !element.key.toLowerCase().contains("foto") &&
                            !element.key
                                .toLowerCase()
                                .contains("foto_referencia"))
                        .where((element) => Preferences.removeVacios
                            ? !(element.value == null || element.value == "")
                            : true)
                        .toList()
                        .map((e) {
                          return "*${e.key.replaceAll("_", " ")}*: ${e.value}";
                        })
                        .toList()
                        .join("\n");
                    debugPrint("files: ${files?.length ?? "No tiene nada"}");
                    await ShareFun.share(
                        titulo: "Comparte este contacto",
                        mensaje: text,
                        files: files);
                  },
                  icon: Icon(Icons.text_snippet,
                      size: 32.sp, color: ThemaMain.primary)),
              Text("Texto",
                  style:
                      TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold))
            ])),
            Card(
                child: Column(children: [
              IconButton(
                  onPressed: () async {
                    showToast("Generando archivo...");
                    var data = (await ShareFun.shareDatas(
                            nombre: "contactos", datas: [contacto]))
                        .firstOrNull;
                    if (data != null) {
                      XFile file = XFile(data.path);
                      await ShareFun.share(
                          titulo: "Objeto de contacto",
                          mensaje: "este archivo contiene datos de un contacto",
                          files: [file]);
                    }
                  },
                  icon: Icon(Icons.offline_share,
                      size: 32.sp, color: ThemaMain.green)),
              Text("Archivo",
                  style:
                      TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold))
            ])),
            Card(
                child: Column(children: [
              IconButton(
                  onPressed: () async {
                    WidgetsToImageController controller =
                        WidgetsToImageController();
                    showDialog(
                        context: context,
                        builder: (context) => Dialog(
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                  WidgetsToImage(
                                      controller: controller,
                                      child: TarjetaContactoDetalle(
                                          contacto: contacto, compartir: true)),
                                  ElevatedButton.icon(
                                      onPressed: () async {
                                        var file = await controller.capturePng(
                                            pixelRatio: 2);
                                        if (file != null) {
                                          var imagen = await CamaraFun.imagen(
                                              nombre: contacto.nombreCompleto ??
                                                  "Nombre: Sin nombre",
                                              imagenBytes: file);
                                          var intBool = await ShareFun.share(
                                              titulo: "Objeto de contacto",
                                              mensaje: "Tarjeta de contacto",
                                              files: [XFile(imagen!.path)]);
                                          intBool == 0
                                              ? Navigation.popTwice()
                                              : null;
                                        }
                                      },
                                      label: Text("Compartir",
                                          style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.bold)),
                                      icon: Icon(Icons.share))
                                ])));
                  },
                  icon: Icon(Icons.image, size: 32.sp, color: ThemaMain.red)),
              Text("Imagen",
                  style:
                      TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold))
            ]))
          ])
    ]));
  }
}
