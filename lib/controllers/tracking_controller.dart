import 'package:enrutador/models/tracking_model.dart';
import 'package:sqflite/sqflite.dart' as sql;

var nombreDB = "tracking";

class TrackingController {
  static Future<void> create(sql.Database database) async {
    await database.execute("""CREATE TABLE $nombreDB(
        empleado_id TEXT,
        lat TEXT,
        long TEXT,
        time TEXT
      )""");
  }

  static Future<sql.Database> database() async {
    return sql.openDatabase('app_$nombreDB.db',
        version: 1,
        onCreate: (db, ver) => create(db),
        onUpgrade: (db, oldVersion, newVersion) => create(db));
  }

  static Future<void> insert(TrackingModel data) async {
    final db = await database();

    await db.insert(nombreDB, data.copyWith(time: DateTime.now()).toJson());
  }

  static Future<void> update(TrackingModel data) async {
    final db = await database();
    await db.update(nombreDB, data.copyWith(time: DateTime.now()).toJson(),
        where: "lat = ? && long = ?",
        whereArgs: [data.lat, data.long],
        conflictAlgorithm: sql.ConflictAlgorithm.replace);
  }

  static Future<List<TrackingModel>> get() async {
    final db = await database();
    var data = await db.query(nombreDB);
    List<TrackingModel> model = [];
    for (var element in data) {
      var temp = TrackingModel.fromJson(element);
      model.add(temp);
    }
    return model;
  }

  static Future<void> deleteByContactoId(String contactoId) async {
    final db = await database();
    await db
        .delete(nombreDB, where: "empleado_id = ?", whereArgs: [contactoId]);
  }
}
