import 'package:enrutador/models/tracking_model.dart';
import 'package:enrutador/utilities/theme/theme_app.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oktoast/oktoast.dart';
import 'package:sizer/sizer.dart';

class CardTracking extends StatelessWidget {
  final List<TrackingModel> items;

  const CardTracking({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final inicio = items.first;
    final fin = items.last;

    final diff = (inicio.time != null && fin.time != null)
        ? fin.time!.difference(inicio.time!)
        : Duration.zero;
    final horas = diff.inHours;
    final minutos = diff.inMinutes % 60;

    return InkWell(
      borderRadius: BorderRadius.circular(borderRadius),
      onTap: () {},
      onDoubleTap: () {
        showToast("${items.map((e) => "${e.lat}, ${e.long}").toList()}");
      },
      child: Card(
          margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.8.h),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius)),
          elevation: 2,
          child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge de duración en la esquina superior derecha
                    Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                      Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 3.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                              color: ThemaMain.dialogbackground,
                              borderRadius: BorderRadius.circular(20)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.access_time,
                                size: 16.sp, color: ThemaMain.primary),
                            SizedBox(width: 1.w),
                            Text('${horas}h ${minutos}m',
                                style: TextStyle(
                                    color: ThemaMain.primary,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600))
                          ]))
                    ]),

                    // Inicio de jornada
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(children: [
                            Container(
                                padding: EdgeInsets.all(1.w),
                                decoration: BoxDecoration(
                                    color: ThemaMain.green,
                                    shape: BoxShape.circle),
                                child: Icon(Icons.play_arrow,
                                    color: ThemaMain.white, size: 18.sp)),
                          ]),
                          SizedBox(width: 3.w),
                          Expanded(
                              child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                Text('Inicio de jornada',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14.sp)),
                                Text(
                                    inicio.time != null
                                        ? DateFormat('hh:mm a')
                                            .format(inicio.time!)
                                        : '--:--',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.sp))
                              ]))
                        ]),
                    Padding(
                        padding: EdgeInsets.only(left: 3.w),
                        child: Container(
                            width: 2, height: 2.2.h, color: ThemaMain.grey)),
                    // Fin de jornada
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                              padding: EdgeInsets.all(1.w),
                              decoration: BoxDecoration(
                                  color: ThemaMain.red, shape: BoxShape.circle),
                              child: Icon(Icons.stop,
                                  color: ThemaMain.white, size: 18.sp)),
                          SizedBox(width: 3.w),
                          Expanded(
                              child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                Text('Fin de jornada',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14.sp)),
                                Text(
                                    fin.time != null
                                        ? DateFormat('hh:mm a')
                                            .format(fin.time!)
                                        : '--:--',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.sp))
                              ]))
                        ]),

                    // Puntos intermedios
                    if (items.length > 2) ...[
                      SizedBox(height: 1.5.h),
                      Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                              horizontal: 3.w, vertical: 0.8.h),
                          decoration: BoxDecoration(
                              color: ThemaMain.dialogbackground,
                              borderRadius:
                                  BorderRadius.circular(borderRadius)),
                          child: Row(children: [
                            Icon(Icons.location_on,
                                size: 16.sp, color: ThemaMain.darkBlue),
                            SizedBox(width: 1.5.w),
                            Text(
                                'Puntos intermedios registrados: +${items.length - 2} puntos',
                                style: TextStyle(
                                    color: ThemaMain.darkBlue,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500))
                          ]))
                    ]
                  ]))),
    );
  }
}
