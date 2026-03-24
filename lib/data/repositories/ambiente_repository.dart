import 'package:cloud_firestore/cloud_firestore.dart';
import '/data/models/ambiente_model.dart';

class AmbienteRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'ambientesena_ambiente';

  //Consultar todos los ambientes//
  Future<List<AmbienteModel>> getAll() async {
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs.map((doc) => AmbienteModel.fromMap(doc.data(), doc.id)).toList();
  }
  //adicionar ambientes//
  Future<void> add(AmbienteModel ambiente) async {
    await _firestore.collection(collection).add(ambiente.toMap());
  }

  //actualizar ambiente//
  Future<void> update(AmbienteModel ambiente) async{
    await _firestore.collection(collection).doc(ambiente.id).update(ambiente.toMap());
  }

  // eliminar ambiente//
  Future<void> delete(String id) async{
    await _firestore.collection(collection).doc(id).delete();
  }
}