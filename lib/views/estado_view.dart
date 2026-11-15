import 'package:enrutador/controllers/estado_controller.dart';
import 'package:enrutador/models/estado_model.dart';
import 'package:enrutador/utilities/main_provider.dart';
import 'package:enrutador/utilities/services/dialog_services.dart';
import 'package:enrutador/utilities/share_fun.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:enrutador/views/dialogs/dialogs_estados.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:oktoast/oktoast.dart';
import 'package:provider/provider.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';
import 'package:sizer/sizer.dart';
import 'package:timelines_plus/timelines_plus.dart';
import '../controllers/fireController/estado_fire.dart';
import 'widgets/list_estado_widget.dart';

class EstadoView extends StatefulWidget {
  const EstadoView({super.key});

  @override
  State<EstadoView> createState() => _TiposViewState();
}

class _TiposViewState extends State<EstadoView> {
  final ScrollController itemScrollController = ScrollController();
  List<bool> selects = [];
  bool carga = false;
  List<EstadoModel> estados = [];
  @override
  void initState() {
    super.initState();
    send();
  }

  Future<void> send() async {
    setState(() {
      carga = false;
    });
    selects = [];
    estados = await EstadoController.getItems();
    selects.addAll(estados.map((e) => false).toList());
    setState(() {
      carga = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MainProvider>(context);
    return PopScope(
        onPopInvokedWithResult: (didPop, result) async =>
            provider.estados = await EstadoController.getItems(),
        child: Scaffold(
            appBar: AppBar(
                title: Text("Estados", style: TextStyle(fontSize: 18.sp)),
                actions: [
                  if (estados.isNotEmpty &&
                          (provider.usuario?.adminTipo ?? 0) == 5 ||
                      (provider.usuario?.adminTipo ?? 0) == -1)
                    ElevatedButton.icon(
                        onPressed: () => Dialogs.showMorph(
                            title: "Estados",
                            description:
                                "¿Enviar directamente para que se guarden en la base de datos?",
                            loadingTitle: "Enviando",
                            onAcceptPressed: (context) async {
                              for (var i = 0; i < estados.length; i++) {
                                await EstadoFire.send(estado: estados[i]);
                              }
                              showToast("Estados enviados correctamente");
                              send();
                            }),
                        icon: RiveAnimatedIcon(
                            riveIcon: RiveIcon.reload2,
                            color: ThemaMain.green,
                            height: 22.sp,
                            strokeWidth: 2.w,
                            width: 22.sp),
                        label: Text("Todo", style: TextStyle(fontSize: 14.sp))),
                  ElevatedButton.icon(
                      onPressed: () async {
                        var estados = await EstadoController.getItems();
                        Dialogs.showMorph(
                            title: "Estados",
                            description:
                                "Estas seguro de enviar los ${estados.length} estado(s)\nEste proceso puede tardar unos segundos dependiendo de el tamaño de los datos obtenidos",
                            loadingTitle: "procesando",
                            onAcceptPressed: (context) async {
                              var archivo = await ShareFun.shareDatas(
                                  nombre: "estados", datas: estados);
                              if (archivo.isNotEmpty) {
                                await ShareFun.share(
                                    titulo:
                                        "Este es un contenido compacto de tipos",
                                    mensaje: "objeto de contactos",
                                    files: archivo
                                        .map((e) => XFile(e.path))
                                        .toList());
                              }
                            });
                      },
                      label: Text("Enviar todo",
                          style: TextStyle(fontSize: 14.sp)),
                      icon: Icon(Icons.done_all,
                          color: ThemaMain.primary, size: 20.sp)),
                  if (selects.any((element) => element == true))
                    ElevatedButton(
                        onPressed: () async {
                          List<EstadoModel> temp = [];
                          for (var i = 0; i < selects.length; i++) {
                            if (selects[i]) {
                              temp.add(estados[i]);
                            }
                          }
                          var archivo = await ShareFun.shareDatas(
                              nombre: "tipos", datas: temp);
                          if (archivo.isNotEmpty) {
                            await ShareFun.share(
                                titulo:
                                    "Este es un contenido compacto de tipos",
                                mensaje: "objeto de contactos",
                                files:
                                    archivo.map((e) => XFile(e.path)).toList());
                          }
                        },
                        child: Text(
                            "Enviar (${selects.where((element) => element == true).length})",
                            style: TextStyle(fontSize: 14.sp)))
                ]),
            body: !carga
                ? Center(
                    child: LoadingAnimationWidget.twoRotatingArc(
                        color: ThemaMain.primary, size: 36.sp))
                : estados.isEmpty
                    ? Center(
                        child: TextButton.icon(
                            onPressed: () async {
                              bool result = false;
                              await Dialogs.showMorph(
                                  title: "Descargar estados",
                                  description:
                                      "Desea descargar los estados de la base de datos?",
                                  loadingTitle: "procesando",
                                  onAcceptPressed: (context) async =>
                                      setState(() {
                                        result = true;
                                      }));
                              if (result) {
                                carga = false;
                                var cont = await EstadoFire.getItems();
                                for (var element in cont) {
                                  await EstadoController.insert(element);
                                }
                                await send();
                              }
                            },
                            icon: Icon(Icons.refresh, size: 24.sp),
                            label: Text("No se ha ingresado ningun estado",
                                style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold))))
                    : RefreshIndicator(
                        onRefresh: () async {
                          bool result = false;
                          await Dialogs.showMorph(
                              title: "Descargar estados",
                              description:
                                  "Desea descargar los estados de la base de datos?",
                              loadingTitle: "procesando",
                              onAcceptPressed: (context) async => setState(() {
                                    result = true;
                                  }));
                          if (result) {
                            carga = false;
                            var cont = await EstadoFire.getItems();
                            for (var element in cont) {
                              await EstadoController.insert(element);
                            }
                            await send();
                          }
                        },
                        child: Scrollbar(
                            interactive: true,
                            controller: itemScrollController,
                            child: Timeline.builder(
                                controller: itemScrollController,
                                theme: TimelineThemeData.vertical(),
                                itemBuilder: (context, index) =>
                                    Column(children: [
                                      SizedBox(
                                          height: 1.h,
                                          child: DashedLineConnector()),
                                      ListEstadoWidget(
                                          share: true,
                                          estado: estados[index],
                                          selected: selects[index],
                                          selectedVisible: true,
                                          onSelected: (p0) => setState(() {
                                                selects[index] =
                                                    !selects[index];
                                              }),
                                          fun: () async {
                                            await showDialog(
                                                context: context,
                                                builder: (context) =>
                                                    DialogsEstados(
                                                        estado:
                                                            estados[index]));
                                            await send();
                                          },
                                          dense: false),
                                      SizedBox(
                                          height: .75.h,
                                          child: DashedLineConnector()),
                                      if (estados.length - 1 == index)
                                        DotIndicator()
                                    ]),
                                itemCount: estados.length))),
            floatingActionButton: (provider.usuario?.adminTipo ?? 0) == 5 ||
                    (provider.usuario?.adminTipo ?? 0) == -1
                ? FloatingActionButton(
                    onPressed: () async {
                      await showDialog(
                          context: context,
                          builder: (context) => DialogsEstados(estado: null));
                      await send();
                    },
                    child: Icon(Icons.add_comment, size: 24.sp))
                : null));
  }
}
