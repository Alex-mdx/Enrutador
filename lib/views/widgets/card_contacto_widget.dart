import 'package:auto_size_text/auto_size_text.dart';
import 'package:enrutador/controllers/contacto_controller.dart';
import 'package:enrutador/models/contacto_model.dart';
import 'package:enrutador/utilities/main_provider.dart';
import 'package:enrutador/utilities/theme/theme_app.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:enrutador/views/dialogs/dialog_compartir.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:oktoast/oktoast.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:substring_highlight/substring_highlight.dart';
import '../../controllers/tipo_controller.dart';
import 'package:badges/badges.dart' as bd;

import '../../utilities/number_fun.dart';
import '../../utilities/pluscode_fun.dart';

class CardContactoWidget extends StatelessWidget {
  final ContactoModelo contacto;
  final Function(ContactoModelo) funContact;
  final bool naviPc;
  final bool compartir;
  final bool selectedVisible;
  final bool? selected;
  final Function(bool?) onSelected;
  final String entrada;
  const CardContactoWidget(
      {super.key,
      required this.contacto,
      required this.funContact,
      required this.compartir,
      required this.selectedVisible,
      this.selected,
      required this.onSelected,
      this.entrada = '',
      this.naviPc = true});

  @override
  Widget build(BuildContext context) {
    return bd.Badge(
        badgeStyle: bd.BadgeStyle(badgeColor: Colors.transparent),
        showBadge: (contacto.estado != null && (contacto.estado ?? -1) != -1) ||
            contacto.zonas.isNotEmpty,
        position: bd.BadgePosition.topStart(start: 0, top: -8),
        badgeAnimation: bd.BadgeAnimation.fade(),
        badgeContent: Container(
            padding: EdgeInsets.symmetric(horizontal: .5.w, vertical: .1.h),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                color: ThemaMain.black),
            child: Consumer<MainProvider>(
                builder: (context, provider, child) => Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (contacto.estado != null &&
                              (contacto.estado ?? -1) != -1)
                            Icon(Icons.circle,
                                color: provider.estados
                                    .firstWhereOrNull((element) =>
                                        element.id == contacto.estado)
                                    ?.color,
                                size: 13.sp),
                          Container(
                              width: 6.w,
                              alignment: Alignment.center,
                              child: AutoSizeText(
                                  contacto.zonas
                                      .map((e) =>
                                          provider.zonas
                                              .firstWhereOrNull(
                                                  (z) => z.id == e)
                                              ?.nombre ??
                                          "")
                                      .join("-"),
                                  maxLines: 1,
                                  minFontSize: 6,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 13.sp,
                                      color: ThemaMain.white,
                                      fontWeight: FontWeight.bold)))
                        ]))),
        child: GestureDetector(
            onTap: () => funContact(contacto),
            child: Card(
                child: Padding(
                    padding: EdgeInsets.only(
                        left: .5.w, right: 2.w, top: .5.h, bottom: .5.h),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                              constraints: BoxConstraints(maxWidth: 23.w),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (selectedVisible)
                                      Checkbox.adaptive(
                                          activeColor: ThemaMain.green,
                                          value: selected,
                                          onChanged: (value) =>
                                              onSelected(value)),
                                    FutureBuilder(
                                        future: TipoController.getItem(
                                            data: contacto.tipo ?? -1),
                                        builder: (context, data) => Stack(
                                                alignment: Alignment.center,
                                                children: [
                                                  Icon(Icons.circle,
                                                      color: ThemaMain.second,
                                                      size: 26.sp),
                                                  Icon(
                                                      data.data?.icon ??
                                                          Icons.person,
                                                      size: 22.sp,
                                                      color: data.data?.color ??
                                                          ThemaMain.primary)
                                                ]))
                                  ])),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                SubstringHighlight(
                                    text:
                                        "${contacto.nombreCompleto ?? "Sin nombre"}${kDebugMode ? "|${contacto.tipo}|${contacto.estado}|${contacto.id}" : ""}",
                                    term: entrada,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textStyle: TextStyle(
                                        color: ThemaMain.darkBlue,
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.bold),
                                    textStyleHighlight: TextStyle(
                                        fontSize: 16.sp,
                                        color: ThemaMain.primary,
                                        fontWeight: FontWeight.bold)),
                                Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Expanded(
                                            flex: 2,
                                            child: InkWell(
                                                enableFeedback: naviPc,
                                                onTap: () =>
                                                    funContact(contacto),
                                                onLongPress: () async {
                                                  if (naviPc) {
                                                    await Clipboard.setData(
                                                        ClipboardData(
                                                            text: PlusCodeFun.psCODE(
                                                                contacto
                                                                    .latitud,
                                                                contacto
                                                                    .longitud)));
                                                    showToast(
                                                        "Plus Code copiado");
                                                  }
                                                },
                                                child: AutoSizeText(
                                                    PlusCodeFun.psCODE(
                                                        contacto.latitud,
                                                        contacto.longitud),
                                                    style: TextStyle(
                                                        fontSize: 15.sp,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontStyle:
                                                            FontStyle.italic),
                                                    maxLines: 1,
                                                    minFontSize: 12,
                                                    textAlign: TextAlign.end,
                                                    overflow: TextOverflow
                                                        .ellipsis))),
                                        Expanded(
                                            flex: 3,
                                            child: AutoSizeText(
                                                contacto.domicilio?.substring(
                                                        contacto.domicilio!
                                                            .toLowerCase()
                                                            .indexOf("colonia")
                                                            .clamp(
                                                                0,
                                                                contacto
                                                                    .domicilio!
                                                                    .length)) ??
                                                    "Sin domicilio",
                                                maxLines: 1,
                                                minFontSize: 12,
                                                textAlign: TextAlign.end,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    TextStyle(fontSize: 15.sp)))
                                      ]),
                                      Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            SubstringHighlight(
                                                text:
                                                    "Tel: ${naviPc ? contacto.numero ?? 0 : NumberFun.formatNumberWithLadaAndParentheses(contacto.numero?.toString())}",
                                                term: entrada,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                textStyle: TextStyle(
                                                    fontSize: 14.sp,
                                                    color: ThemaMain.darkBlue),
                                                textStyleHighlight: TextStyle(
                                                    fontSize: 15.sp,
                                                    color: ThemaMain.primary,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            SubstringHighlight(
                                                text:
                                                    "Otro: ${naviPc ? contacto.otroNumero ?? "0" : NumberFun.formatNumberWithLadaAndParentheses(contacto.otroNumero?.toString())}",
                                                term: entrada,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                textStyle: TextStyle(
                                                    fontSize: 14.sp,
                                                    color: ThemaMain.darkBlue),
                                                textStyleHighlight: TextStyle(
                                                    fontSize: 15.sp,
                                                    color: ThemaMain.primary,
                                                    fontWeight:
                                                        FontWeight.bold))
                                          ])
                                    ])
                              ])),
                          if (compartir)
                            IconButton.filled(
                                onPressed: () async {
                                  var temp = await ContactoController.getItem(
                                      lat: contacto.latitud,
                                      lng: contacto.longitud);
                                  showDialog(
                                      context: context,
                                      builder: (context) =>
                                          DialogCompartir(contacto: temp!));
                                },
                                iconSize: 20.sp,
                                icon: Icon(Icons.share, color: ThemaMain.white))
                        ])))));
  }
}
