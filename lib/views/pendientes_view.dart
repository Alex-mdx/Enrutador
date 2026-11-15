import 'package:enrutador/controllers/fireController/pendiente_fire.dart';
import 'package:enrutador/models/pendiente_model.dart';
import 'package:enrutador/models/usuario_model.dart';
import 'package:enrutador/utilities/main_provider.dart';
import 'package:enrutador/utilities/preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:line_icons/line_icons.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import '../controllers/fireController/usuario_fire.dart';
import '../utilities/theme/theme_color.dart';
import 'widgets/extras/card_pendientes.dart';

class PendientesView extends StatefulWidget {
  const PendientesView({super.key});

  @override
  State<PendientesView> createState() => _PendientesViewState();
}

class _PendientesViewState extends State<PendientesView> {
  bool cargando = false;
  List<PendienteModel> pendientes = [];
  late UsuarioModel arguments;

  final ScrollController itemScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      arguments = ModalRoute.of(context)!.settings.arguments as UsuarioModel;
      _cargarPendientes();
    });
  }

  Future<void> _cargarPendientes() async {
    setState(() => cargando = true);

    if (Preferences.propiosPendientes) {
      List<UsuarioModel> usuarios = [];
      var temp = await UsuarioFire.getItems(
          table: "id", query: arguments.children, itsNumber: true);
      usuarios = temp;
      var nuevos = await PendienteFire.getItems(
          table: "empleado_id",
          query: [arguments.empleadoId, ...usuarios.map((e) => e.empleadoId)],
          limit: 20);
      nuevos
          .sort((a, b) => b.fechaPendiente.isBefore(a.fechaPendiente) ? 1 : -1);
      setState(() => pendientes = nuevos);
    } else {
      List<UsuarioModel> usuariosHijos = [];
      if (arguments.children.isNotEmpty) {
        usuariosHijos = await UsuarioFire.getItems(
            table: "id", query: arguments.children, itsNumber: true);
      }
      List<String> empleadosTarget = [
        if (arguments.empleadoId != null) arguments.empleadoId!,
        ...usuariosHijos.map((e) => e.empleadoId).whereType<String>()
      ];

      List<PendienteModel> nuevos = [];
      if (empleadosTarget.isNotEmpty) {
        nuevos = await PendienteFire.getItems(
            table: "empleado_id", query: empleadosTarget, limit: 50);
      }

      nuevos
          .sort((a, b) => b.fechaPendiente.isBefore(a.fechaPendiente) ? 1 : -1);
      setState(() => pendientes = nuevos);
    }
    setState(() => cargando = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MainProvider>(context);
    return Scaffold(
        appBar: AppBar(
            title: Text("Pendientes",
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            actions: [
              Card(
                  elevation: 0,
                  child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 1.w, vertical: 0),
                      child: Row(spacing: 1.w, children: [
                        Tooltip(
                            message:
                                "Todos los pendientes de usuarios que tengas por debajo de tu jerarquia",
                            child: Text("Todos",
                                style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.bold))),
                        if ((provider.usuario?.adminTipo ?? 0) >= 3 ||
                            (provider.usuario?.adminTipo ?? 0) == -1)
                          Switch.adaptive(
                              applyCupertinoTheme: true,
                              padding: EdgeInsets.zero,
                              thumbIcon: WidgetStatePropertyAll(Icon(
                                  Preferences.propiosPendientes
                                      ? LineIcons.user
                                      : LineIcons.users,
                                  color: ThemaMain.background,
                                  size: 16.sp)),
                              inactiveThumbColor: ThemaMain.darkBlue,
                              activeThumbColor: ThemaMain.primary,
                              value: Preferences.propiosPendientes,
                              onChanged: (value) async {
                                setState(() => Preferences.propiosPendientes =
                                    !Preferences.propiosPendientes);
                                await _cargarPendientes();
                              }),
                        Tooltip(
                            message:
                                "Solo los pendientes asignados a ti, adjunto a los hijos que tengas",
                            child: Text("Mios",
                                style: TextStyle(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.bold)))
                      ])))
            ]),
        body: cargando
            ? Center(
                child: LoadingAnimationWidget.hexagonDots(
                    color: ThemaMain.primary, size: 32.sp))
            : pendientes.isEmpty
                ? Center(
                    child: Text(
                        "No hay pendientes ${Preferences.propiosPendientes ? "propios" : "generales"}",
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.bold)))
                : Scrollbar(
                    interactive: true,
                    controller: itemScrollController,
                    child: ListView.builder(
                        controller: itemScrollController,
                        itemCount: pendientes.length,
                        itemBuilder: (context, index) => CardPendientes(
                            pendientes: pendientes[index],
                            fun: () => _cargarPendientes()))));
  }
}
