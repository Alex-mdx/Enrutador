import 'dart:developer';

import 'package:enrutador/controllers/estado_controller.dart';
import 'package:enrutador/models/estado_model.dart';
import 'package:enrutador/utilities/services/navigation_services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_material_color_picker/flutter_material_color_picker.dart';
import 'package:input_quantity/input_quantity.dart';
import 'package:line_icons/line_icons.dart';
import 'package:oktoast/oktoast.dart';
import 'package:sizer/sizer.dart';

import '../../utilities/services/dialog_services.dart';
import '../../utilities/theme/theme_color.dart';

class DialogsEstados extends StatefulWidget {
  final EstadoModel? estado;

  const DialogsEstados({super.key, required this.estado});

  @override
  State<DialogsEstados> createState() => _DialogsTiposState();
}

class _DialogsTiposState extends State<DialogsEstados> {
  TextEditingController nombre = TextEditingController();
  TextEditingController descricion = TextEditingController();
  int? orden;
  int max = 1;
  Color? colorsMain;

  @override
  void initState() {
    super.initState();
    name();
    nombre.text = widget.estado?.nombre ?? "";
    descricion.text = widget.estado?.descripcion ?? "";
    orden = widget.estado?.orden ?? 1;
    colorsMain = widget.estado?.color;
  }

  Future<void> name() async {
    var temp = (await EstadoController.getItems()).length + 1;
    setState(() {
      max = temp;
    });
  }

  Future<void> reordenar({required EstadoModel estadoMain}) async {
    var estados = await EstadoController.getItems();
    estados.removeWhere((element) => element.id == estadoMain.id);
    log("${estados.map((e) => e.nombre).toList()}");
    for (var i = 0; i < estados.length; i++) {
      if (i + 1 >= estadoMain.orden) {
        var temp = estados[i].copyWith(orden: i + 2);
        await EstadoController.update(temp);
      } else {
        var temp = estados[i].copyWith(orden: i + 1);
        await EstadoController.update(temp);
      }
    }
  }

  Future<void> reordenarSimple() async {
    var estados = await EstadoController.getItems();
    log("${estados.map((e) => e.nombre).toList()}");
    for (var i = 0; i < estados.length; i++) {
      var temp = estados[i].copyWith(orden: i + 1);
      await EstadoController.update(temp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(widget.estado == null ? "Crear Estado" : "Actualizar Estado",
          style: TextStyle(fontSize: 16.sp)),
      if (widget.estado != null)
        IconButton.filled(
            onPressed: () => Dialogs.showMorph(
                title: "Eliminar estado",
                description: "¿Esta seguro de eliminar este tipo?",
                loadingTitle: "Eliminando",
                onAcceptPressed: (context) async {
                  await EstadoController.deleteItem(widget.estado!.id!);
                  await reordenarSimple();
                  Navigation.pop();
                }),
            icon: Icon(Icons.delete, color: ThemaMain.second),
            iconSize: 20.sp),
      Padding(
          padding: EdgeInsets.all(10.sp),
          child: Column(children: [
            TextFormField(
                controller: nombre,
                decoration: InputDecoration(
                    label: Text("Nombre",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 16.sp,
                            color: ThemaMain.darkGrey)),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h))),
            Divider(),
            TextFormField(
                controller: descricion,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    label: Text("Descripcion",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 16.sp,
                            color: ThemaMain.darkGrey)),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h))),
            Divider(),
            Wrap(runAlignment: WrapAlignment.center, children: [
              Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text("Orden:", style: TextStyle(fontSize: 16.sp)),
                    InputQty.int(
                        decoration: QtyDecorationProps(
                            fillColor: ThemaMain.second,
                            minusBtn: Icon(LineIcons.minusCircle,
                                size: 25.sp, color: ThemaMain.red),
                            plusBtn: Icon(LineIcons.plusCircle,
                                size: 25.sp, color: ThemaMain.green),
                            qtyStyle: QtyStyle.btnOnLeft),
                        maxVal: max,
                        initVal: orden ?? 1,
                        minVal: 1,
                        steps: 1,
                        onQtyChanged: (val) => setState(() {
                              orden = val;
                            }))
                  ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text("Color:", style: TextStyle(fontSize: 16.sp)),
                IconButton(
                    iconSize: 26.sp,
                    onPressed: () => showDialog(
                        context: context,
                        builder: (context) => Dialog(
                            child: Padding(
                                padding: EdgeInsets.all(10.sp),
                                child: MaterialColorPicker(
                                    onColorChange: (Color color) =>
                                        setState(() {
                                          colorsMain = color;
                                        }),
                                    selectedColor: colorsMain ?? Colors.red,
                                    colors: [
                                      Colors.red,
                                      Colors.deepOrange,
                                      Colors.yellow,
                                      Colors.lightGreenAccent,
                                      Colors.cyan,
                                      Colors.deepPurple,
                                      Colors.purpleAccent,
                                      Colors.indigo,
                                      Colors.brown
                                    ])))),
                    icon: Icon(Icons.circle, color: colorsMain ?? Colors.grey))
              ])
            ]),
            ElevatedButton.icon(
                icon: Icon(
                    widget.estado != null ? Icons.comment : Icons.add_comment,
                    size: 22.sp,
                    color: ThemaMain.green),
                onPressed: () async {
                  if (nombre.text.isNotEmpty || nombre.text != "") {
                    if (widget.estado != null) {
                      var newTipo = widget.estado!.copyWith(
                          nombre: nombre.text,
                          descripcion: descricion.text,
                          orden: orden ?? max,
                          color: colorsMain);
                      await EstadoController.update(newTipo);
                      await reordenar(estadoMain: newTipo);
                      showToast("Estado actualizado");
                    } else {
                      EstadoModel estado = EstadoModel(
                          id: null,
                          nombre: nombre.text,
                          descripcion: descricion.text,
                          orden: orden ?? max,
                          color: colorsMain);
                      await EstadoController.insert(estado);
                      await reordenar(estadoMain: estado);
                      showToast("Estado creado");
                    }
                    Navigation.pop();
                  } else {
                    showToast("Ingrese un nombre");
                  }
                },
                label: Text(widget.estado != null ? "Actualizar" : "Crear",
                    style: TextStyle(
                        fontSize: 16.sp, fontWeight: FontWeight.bold)))
          ]))
    ]));
  }
}
