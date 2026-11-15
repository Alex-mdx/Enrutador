import 'package:auto_size_text/auto_size_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enrutador/utilities/services/dialog_services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:m3e_core/m3e_core.dart';
import 'package:oktoast/oktoast.dart';
import 'package:sizer/sizer.dart';

import '../../../controllers/fireController/contacto_fire.dart';
import '../../../models/contacto_model.dart';
import '../../../utilities/theme/theme_color.dart';
import '../sliding_cards/tarjeta_contacto_detalle.dart';

class CardContactoDownload extends StatefulWidget {
  final String contact;
  final List<ContactoModelo> contactoTemp;
  final Function(List<ContactoModelo>) refreshContactos;
  final int index;
  final bool cargaContact;
  final Function(bool) setCargaContact;
  final bool findServidor;

  const CardContactoDownload(
      {super.key,
      required this.contact,
      required this.contactoTemp,
      required this.refreshContactos,
      required this.index,
      required this.cargaContact,
      required this.setCargaContact,
      this.findServidor = false});

  @override
  State<CardContactoDownload> createState() => _CardContactoDownloadState();
}

class _CardContactoDownloadState extends State<CardContactoDownload> {
  bool _isLoadingThis = false;

  Future<void> servidorFind(int idTemp, String empleadoTemp) async {
    setState(() {
      _isLoadingThis = true;
      widget.setCargaContact(true);
    });
    try {
      List<Filter> filtro = [];
      filtro.add(Filter.and(Filter("id", isEqualTo: idTemp),
          Filter("empleado_id", isEqualTo: empleadoTemp)));
      var temp =
          (await ContactoFire.getItemPersonalizado(filters: filtro, max: 1))
              .firstOrNull;
      if (temp != null) {
        widget.contactoTemp.add(temp);
        widget.refreshContactos(widget.contactoTemp);
      } else {
        showToast("No se encontro el contacto");
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingThis = false;
          widget.setCargaContact(false);
        });
      } else {
        widget.setCargaContact(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var idTemp = int.parse(widget.contact.split("-")[0]);
    var empleadoTemp = widget.contact.split("-")[1];

    var exist = (widget.contactoTemp.firstWhereOrNull((element) =>
            (element.id == idTemp) && (element.empleadoId == empleadoTemp))) !=
        null;
    return InkWell(
        onTap: () async {
          if (!widget.cargaContact) {
            if (exist) {
              showDialog(
                  context: context,
                  builder: (context) => Dialog(
                      child: TarjetaContactoDetalle(
                          contacto: widget.contactoTemp.firstWhere((element) =>
                              (element.id == idTemp) &&
                              (element.empleadoId == empleadoTemp)),
                          compartir: true)));
            } else {
              if (widget.findServidor) {
                await Dialogs.showMorph(
                    title: "Buscar",
                    description: "¿Desea buscar el contacto en el servidor?",
                    loadingTitle: "Espere un momento...",
                    onAcceptPressed: (contex) async =>
                        await servidorFind(idTemp, empleadoTemp));
              } else {
                await servidorFind(idTemp, empleadoTemp);
              }
            }
          } else {
            showToast("Hay una descarga de contacto en proceso");
          }
        },
        child: Card.filled(
            color: exist
                ? null
                : widget.cargaContact
                    ? ThemaMain.darkGrey
                    : ThemaMain.grey,
            child: Center(
                child: _isLoadingThis
                    ? M3ELoadingIndicator(
                        shapes: [
                            Shapes.softBurst,
                            Shapes.sunny,
                            Shapes.pill,
                            Shapes.circle,
                            Shapes.burst
                          ],
                        constraints: BoxConstraints.tightFor(
                            width: 35.sp, height: 35.sp),
                        semanticsLabel: 'Cargando',
                        color: ThemaMain.primary,
                        semanticsValue: 'Cargando...')
                    : AutoSizeText("Contacto\n#${widget.index + 1}",
                        minFontSize: 11,
                        maxLines: 2,
                        overflowReplacement: Text("Cont. #${widget.index + 1}"),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16.sp,
                            color: exist ? ThemaMain.primary : null,
                            fontWeight: FontWeight.bold)))));
  }
}
