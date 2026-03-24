import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreTest {
  static Future<void> guardarDatos() async {
    await FirebaseFirestore.instance.collection('aprendices').add({
      'nombre': 'Juanito Moreno',
      'fecha': DateTime.now(),
      'edad': 12,
  });
  }
}