import 'package:enrutador/models/denue_model.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sizer/sizer.dart';
import 'package:substring_highlight/substring_highlight.dart';

class CardDenueWidget extends StatelessWidget {
  final DenueModel denue;
  final Function(DenueModel) onTap;
  final String entrada;

  const CardDenueWidget(
      {super.key, required this.denue, required this.onTap, this.entrada = ''});

  @override
  Widget build(BuildContext context) {
    final direccion = [
      if (denue.calle.isNotEmpty) "C. ${denue.calle}",
      if (denue.numExterior.isNotEmpty) "#${denue.numExterior}",
      if (denue.colonia.isNotEmpty) "Col. ${denue.colonia}",
      if (denue.cp.isNotEmpty) "CP ${denue.cp}",
    ].join(", ");

    return Card(
        child: ListTile(
            onTap: () => onTap(denue),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 2.w, vertical: .5.h),
            leading: CircleAvatar(
                backgroundColor: ThemaMain.green.withValues(alpha: 0.15),
                child: Icon(Icons.store_mall_directory_outlined,
                    color: ThemaMain.green, size: 20.sp)),
            title: SubstringHighlight(
                text: denue.nombre.isNotEmpty ? denue.nombre : "Sin nombre",
                term: entrada,
                textStyle: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: ThemaMain.darkBlue),
                textStyleHighlight: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: ThemaMain.green)),
            subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (denue.claseActividad.isNotEmpty)
                    Padding(
                        padding: EdgeInsets.only(top: .3.h),
                        child: Text(denue.claseActividad,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14.sp,
                                fontStyle: FontStyle.italic,
                                color: ThemaMain.darkGrey))),
                  if (direccion.isNotEmpty)
                    Padding(
                        padding: EdgeInsets.only(top: .2.h),
                        child: Text(direccion,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold))),
                  if (denue.telefono.isNotEmpty)
                    Padding(
                        padding: EdgeInsets.only(top: .2.h),
                        child: Row(children: [
                          Icon(Icons.phone,
                              size: 13.sp, color: ThemaMain.green),
                          SizedBox(width: 1.w),
                          Text(denue.telefono,
                              style: TextStyle(
                                  fontSize: 14.sp, fontWeight: FontWeight.w500))
                        ]))
                ]),
            trailing: Icon(Icons.arrow_forward_ios,
                size: 15.sp, color: ThemaMain.darkGrey)));
  }
}
