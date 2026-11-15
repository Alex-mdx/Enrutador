import 'package:enrutador/controllers/fireController/tipo_fire.dart';
import 'package:enrutador/controllers/tipo_controller.dart';
import 'package:enrutador/models/tipos_model.dart';
import 'package:enrutador/utilities/main_provider.dart';
import 'package:enrutador/utilities/services/dialog_services.dart';
import 'package:enrutador/utilities/share_fun.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:oktoast/oktoast.dart';
import 'package:provider/provider.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';
import 'package:sizer/sizer.dart';
import 'dialogs/dialogs_tipos.dart';
import 'widgets/list_tipo_widget.dart';

class TiposView extends StatefulWidget {
  const TiposView({super.key});

  @override
  State<TiposView> createState() => _TiposViewState();
}

class _TiposViewState extends State<TiposView> {
  final ScrollController itemScrollController = ScrollController();
  List<bool> selects = [];
  bool carga = false;
  List<TiposModelo> contactos = [];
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
    contactos = await TipoController.getItems();
    selects.addAll(contactos.map((e) => false).toList());
    setState(() {
      carga = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MainProvider>(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, result) async =>
          provider.tipos = await TipoController.getItems(),
      child: Scaffold(
          appBar: AppBar(
              title: Text("Tipos", style: TextStyle(fontSize: 18.sp)),
              actions: [
                if (contactos.isNotEmpty &&
                        (provider.usuario?.adminTipo ?? 0) == 5 ||
                    (provider.usuario?.adminTipo ?? 0) == -1)
                  ElevatedButton.icon(
                      onPressed: () => Dialogs.showMorph(
                          title: "Tipos",
                          description:
                              "¿Enviar directamente para que se guarden en la base de datos?",
                          loadingTitle: "Enviando",
                          onAcceptPressed: (context) async {
                            for (var i = 0; i < contactos.length; i++) {
                              await TipoFire.send(tipo: contactos[i]);
                            }
                            showToast("Tipos enviados correctamente");
                            await send();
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
                      var tipo = await TipoController.getItems();
                      Dialogs.showMorph(
                          title: "Tipos",
                          description:
                              "Estas seguro de enviar los ${tipo.length} tipo(s)\nEste proceso puede tardar unos segundos dependiendo de el tamaño de los datos obtenidos",
                          loadingTitle: "procesando",
                          onAcceptPressed: (context) async {
                            var archivo = await ShareFun.shareDatas(
                                nombre: "tipos", datas: tipo);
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
                    label:
                        Text("Enviar todo", style: TextStyle(fontSize: 14.sp)),
                    icon: Icon(Icons.done_all,
                        color: ThemaMain.primary, size: 20.sp)),
                if (selects.any((element) => element == true))
                  ElevatedButton(
                      onPressed: () async {
                        List<TiposModelo> temp = [];
                        for (var i = 0; i < selects.length; i++) {
                          if (selects[i]) {
                            temp.add(contactos[i]);
                          }
                        }
                        var archivo = await ShareFun.shareDatas(
                            nombre: "tipos", datas: temp);
                        if (archivo.isNotEmpty) {
                          await ShareFun.share(
                              titulo: "Este es un contenido compacto de tipos",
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
              : contactos.isEmpty
                  ? Center(
                      child: TextButton.icon(
                          onPressed: () async {
                            bool result = false;
                            await Dialogs.showMorph(
                                title: "Descargar tipos",
                                description:
                                    "Desea descargar los tipos de la base de datos?",
                                loadingTitle: "procesando",
                                onAcceptPressed: (context) async =>
                                    setState(() {
                                      result = true;
                                    }));
                            if (result) {
                              carga = false;
                              var cont = await TipoFire.getItems();
                              for (var element in cont) {
                                await TipoController.insert(element);
                              }
                              await send();
                            }
                          },
                          icon: Icon(Icons.refresh, size: 20.sp),
                          label: Text("No se ha ingresado ningun tipo",
                              style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold))))
                  : RefreshIndicator(
                      onRefresh: () async {
                        bool result = false;
                        await Dialogs.showMorph(
                            title: "Descargar tipos",
                            description:
                                "Desea descargar los tipos de la base de datos?",
                            loadingTitle: "procesando",
                            onAcceptPressed: (context) async => setState(() {
                                  result = true;
                                }));
                        if (result) {
                          carga = false;
                          var cont = await TipoFire.getItems();
                          for (var element in cont) {
                            await TipoController.insert(element);
                          }
                          await send();
                        }
                      },
                      child: Scrollbar(
                          interactive: true,
                          controller: itemScrollController,
                          child: ListView.builder(
                              controller: itemScrollController,
                              shrinkWrap: true,
                              itemCount: contactos.length,
                              itemBuilder: (context, index) {
                                TiposModelo tipo = contactos[index];
                                return ListTipoWidget(
                                    share: true,
                                    tipo: tipo,
                                    selected: selects[index],
                                    selectedVisible: true,
                                    onSelected: (p0) => setState(() {
                                          selects[index] = !selects[index];
                                        }),
                                    fun: () async {
                                      await showDialog(
                                          context: context,
                                          builder: (context) =>
                                              DialogsTipos(tipo: tipo));
                                      await send();
                                    });
                              }))),
          floatingActionButton: (provider.usuario?.adminTipo ?? 0) == 5 ||
                  (provider.usuario?.adminTipo ?? 0) == -1
              ? FloatingActionButton(
                  onPressed: () async {
                    await showDialog(
                        context: context,
                        builder: (context) => DialogsTipos(tipo: null));
                    await send();
                  },
                  child: Icon(Icons.add_comment, size: 24.sp))
              : null),
    );
  }
}
