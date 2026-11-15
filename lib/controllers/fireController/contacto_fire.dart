import 'dart:developer';

import 'package:enrutador/utilities/trans_fun.dart';
import 'package:oktoast/oktoast.dart';

import '../../models/referencia_model.dart';
import '../../utilities/services/dialog_services.dart';
import 'fire_constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enrutador/utilities/textos.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/contacto_model.dart';
import 'referencia_fire.dart';

class ContactoFire {
  static final db = FirebaseFirestore.instance;
  static String name = "contactos";

  static Future<String?> getDocId({required int? id}) async {
    if (id == null) return null;
    final querySnapshot = await db
        .collection(name)
        .where("id", isEqualTo: id)
        .limit(1)
        .get(options);
    if (querySnapshot.docs.isEmpty) return null;
    return querySnapshot.docs.first.id;
  }

  static Future<ContactoModelo?> getItem({required int? id}) async {
    if (id == null) return null;
    final querySnapshot = await db
        .collection(name)
        .where("id", isEqualTo: id)
        .limit(1)
        .get(options);
    if (querySnapshot.docs.isEmpty) return null;
    return ContactoModelo.fromJson(querySnapshot.docs.first.data());
  }

  static Future<int> countItems({List<Filter>? filters}) async {
    Query<Map<String, dynamic>> query = db.collection(name);
    if (filters != null && filters.isNotEmpty) {
      for (var f in filters) {
        query = query.where(f);
      }
    }
    final querySnapshot = await query.count().get();
    return querySnapshot.count ?? 0;
  }

  static Future<List<ContactoModelo>> getItemPersonalizado(
      {int? id,
      List<Filter>? filters,
      int max = 50,
      String orderBy = "nombre_completo",
      bool descending = false}) async {
    Query<Map<String, dynamic>> query = db.collection(name);
    if (id != null || (filters != null && filters.isNotEmpty)) {
      if (filters != null && filters.isNotEmpty) {
        for (var f in filters) {
          query = query.where(f);
        }
      } else if (id != null) {
        query = query.where("id", isEqualTo: id);
      }
    }
    query = query.orderBy(orderBy, descending: descending).limit(max);
    final querySnapshot = await query.get();
    return querySnapshot.docs
        .map((doc) => ContactoModelo.fromJson(doc.data()))
        .toList();
  }

  static Future<bool> deleteItem({required ContactoModelo model}) async {
    try {
      final querySnapshot = await db
          .collection(name)
          .where("id", isEqualTo: model.id)
          .limit(1)
          .get();
      if (querySnapshot.docs.isEmpty) return false;
      await db.collection(name).doc(querySnapshot.docs.first.id).delete();
      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }

  static Future<(List<ContactoModelo> contacto, List<ReferenciaModelo> ref)>
      getGeneral(
          {int? id,
          List<Filter>? filters,
          int? max,
          String orderBy = "nombre_completo",
          bool descending = false,
          bool saveRef = true,
          bool saveContRef = true}) async {
    List<ContactoModelo> contactoTemp = [];
    List<ReferenciaModelo> referencias = [];
    try {
      var data = await ContactoFire.getItemPersonalizado(
          id: null, filters: filters, max: max ?? 50);
      List<ReferenciaModelo> refTemp = [];
      if (saveRef) {
        for (var element in data) {
          var ref = await ReferenciaFire.getItemRId(id: element.id);
          if (ref != null) {
            refTemp.add(ref);
          }
        }

        contactoTemp = data;
        referencias = refTemp;
        var refStr = referencias
            .where((e) =>
                !contactoTemp.map((r) => r.id).toList().contains(e.idRForenea))
            .map((e) => e.idRForenea)
            .toList();
        log("refStr: $refStr");
        if (refStr.isNotEmpty && saveContRef) {
          await Dialogs.showMorph(
              title: "Contactos Referenciados",
              description:
                  "Se encontraron ${referencias.length} contactos referenciados que no estan en la lista\n¿Deseas agregar estos contactos a la lista para descargar?\nEsta operacion agregara contactos a la lista",
              loadingTitle: "",
              onAcceptPressed: (context) async {
                List<Filter> filter = [];
                filter.add(Filter("id", whereIn: refStr));
                try {
                  var temp = await ContactoFire.getItemPersonalizado(
                      id: null, filters: filter, max: max ?? 50);

                  contactoTemp.addAll(temp);
                } catch (e) {
                  var str = await TransFun.trad(e.toString());
                  showToast("Error: $str");
                  log("Error: ${e.toString()}");
                }
              });
        }
      }
    } catch (e) {
      var str = await TransFun.trad(e.toString());
      showToast("Error: $str");
      log("Error: ${e.toString()}");
    }
    return (contactoTemp, referencias);
  }

  static Future<bool> sendItem(
      {required ContactoModelo data,
      String? table,
      String? query,
      bool itsNumber = false}) async {
    try {
      var doc = await db
          .collection(name)
          .where(table ?? "uuid",
              isEqualTo: itsNumber
                  ? int.tryParse(
                      query ?? FirebaseAuth.instance.currentUser?.uid ?? "")
                  : query ?? FirebaseAuth.instance.currentUser?.uid)
          .limit(1)
          .get(options)
          .timeout(const Duration(seconds: firebaseTimeout));

      var user = doc.docs.firstOrNull == null
          ? null
          : ContactoModelo.fromJson(doc.docs.firstOrNull!.data());
      debugPrint("${user?.toJson() ?? "nada"} - ${doc.docs.firstOrNull?.id}");

      if (user == null) {
        var docId = Textos.randomWord(30);
        await db
            .collection(name)
            .doc(docId)
            .set(data.toFirestore())
            .timeout(const Duration(seconds: firebaseTimeout));
      } else {
        await db
            .collection(name)
            .doc(doc.docs.first.id)
            .update(data.toFirestore())
            .timeout(const Duration(seconds: firebaseTimeout));
      }
      return true;
    } catch (e) {
      var strFunc = await TransFun.trad(e.toString());
      showToast(strFunc);
      debugPrint(strFunc);
      return false;
    }
  }

  static Future<bool> updateNullEmpleado({String? empleadoId}) async {
    try {
      int processedCount = 0;
      const int limit = 30;

      final querySnapshot = await db
          .collection(name)
          .where("empleado_id", isNull: true)
          .limit(limit)
          .get(options)
          .timeout(const Duration(seconds: 120));

      WriteBatch batch = db.batch();
      for (var doc in querySnapshot.docs) {
        batch.update(
            db.collection(name).doc(doc.id), {"empleado_id": empleadoId});
      }

      await batch.commit().timeout(const Duration(seconds: firebaseTimeout));
      processedCount += querySnapshot.docs.length;
      showToast(
          "Se actualizaron $processedCount contactos que tenían empleado_id nulo");
      return true;
    } catch (e) {
      showToast("Error al actualizar empleado_id nulo en lotes: $e");
      return false;
    }
  }
}
