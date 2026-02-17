import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final db = FirebaseFirestore.instance;

  Future saveEmployee(String id, String name, List<double> embedding) async {
    await db.collection('employees').doc(id).set({
      "name": name,
      "embedding": embedding,
    });
  }

  Future<List<Map<String, dynamic>>> getEmployees() async {
    final snap = await db.collection('employees').get();

    return snap.docs.map((e) => {
      "id": e.id,
      "name": e["name"],
      "embedding": List<double>.from(e["embedding"]),
    }).toList();
  }

  Future markAttendance(String id, String name) async {
    await db.collection('attendance').add({
      "empId": id,
      "name": name,
      "time": FieldValue.serverTimestamp(),
      "device": "android"
    });
  }
}
