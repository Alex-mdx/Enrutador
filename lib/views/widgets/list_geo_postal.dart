import 'package:enrutador/models/geo_postal_model.dart';
import 'package:enrutador/utilities/main_provider.dart';
import 'package:enrutador/utilities/theme/theme_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import 'package:line_icons/line_icons.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

import 'map_widget/lauch_main_icon.dart';

class ListGeoPostal extends StatelessWidget {
  final GeoPostalModel model;
  const ListGeoPostal({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MainProvider>(context);
    return ListTile(
        onTap: () async {
          provider.mapSeguir = false;
          await provider.animaMap.animateTo(
              duration: Duration(seconds: 1),
              rotation: 0,
              zoom: 15,
              dest: LatLng(model.lat,model.lng));
        },
        dense: true,
        minVerticalPadding: 1,
        leading: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.circle, size: 26.sp, color: ThemaMain.white),
            Icon(LineIcons.mapSigns, size: 24.sp, color: ThemaMain.yellow)
          ]
        ),
        contentPadding: EdgeInsets.zero,trailing: LauchMainIcon(coordenadas: LatLng(model.lat,model.lng), words: null),
        title: Text("${model.adminName2}, ${model.adminName1}, ${model.postalCode}",
            style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                backgroundColor: ThemaMain.white)),
        subtitle: Text(
            "${model.placeName}, ${model.iso31662}, ${model.countryCode}",
            style:
                TextStyle(fontSize: 15.sp, backgroundColor: ThemaMain.white)));
  }
}
