import 'package:enrutador/controllers/tracking_controller.dart';
import 'package:enrutador/models/tracking_model.dart';
import 'package:enrutador/utilities/preferences.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:enrutador/views/widgets/extras/card_tracking.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sizer/sizer.dart';
import 'package:sticky_grouped_list/sticky_grouped_list.dart';

class RutasView extends StatefulWidget {
  const RutasView({super.key});

  @override
  State<RutasView> createState() => _RutasViewState();
}

class _RutasViewState extends State<RutasView> {
  final GroupedItemScrollController itemScrollController =
      GroupedItemScrollController();
  bool carga = false;
  List<List<TrackingModel>> trackingsPorDia = [];

  @override
  void initState() {
    super.initState();
    send();
  }

  Future<void> send() async {
    setState(() {
      carga = false;
    });
    final data = await TrackingController.get();
    final validos = data.where((t) => t.time != null).toList()
      ..sort((a, b) => a.time!.compareTo(b.time!));

    final Map<DateTime, List<TrackingModel>> porDia = {};
    for (final t in validos) {
      final fecha = DateTime(t.time!.year, t.time!.month, t.time!.day);
      porDia.putIfAbsent(fecha, () => []).add(t);
    }

    trackingsPorDia = porDia.values.toList();
    setState(() {
      carga = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tracking'),
        actions: [
          IconButton(
              onPressed: () async {
                await TrackingController.deleteByContactoId(
                    Preferences.empleadoIdVis);
                await send();
              },
              icon: Icon(Icons.delete))
        ],
      ),
      body: !carga
          ? Center(
              child: LoadingAnimationWidget.staggeredDotsWave(
                  color: ThemaMain.primary, size: 32.sp))
          : trackingsPorDia.isEmpty
              ? Center(
                  child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Text('Sin registros de tracking',
                          style: TextStyle(
                              fontSize: 16.sp, fontWeight: FontWeight.w500))))
              : StickyGroupedListView<List<TrackingModel>, DateTime>(
                  elements: trackingsPorDia,
                  itemScrollController: itemScrollController,
                  order: StickyGroupedListOrder.DESC,
                  groupBy: (List<TrackingModel> element) {
                    final fecha = element.first.time!;
                    return DateTime(fecha.year, fecha.month, fecha.day);
                  },
                  groupSeparatorBuilder: (List<TrackingModel> element) =>
                      Container(
                          width: double.infinity,
                          color: ThemaMain.background,
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 1.h),
                          child: Text(
                              DateFormat('EEEE d MMM yyyy', 'es')
                                  .format(element.first.time!),
                              style: TextStyle(
                                color: ThemaMain.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                              ))),
                  itemBuilder: (context, List<TrackingModel> element) =>
                      CardTracking(items: element)),
    );
  }
}
