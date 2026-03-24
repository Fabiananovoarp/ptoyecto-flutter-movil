import 'package:cloud_firestore/cloud_firestore.dart';
import '/data/models/instructor_model.dart';

class InstructorRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'ambientesena_instructor';
   
   //conusltar instructor//
   Future<List<InstructorModel>> getAll() async{
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs.map((doc)=> InstructorModel.fromMap(doc.data(), doc.id)).toList();
   }

   //adicionar instructor//
   Future<void> addInstructor(InstructorModel instructor)async{
    await _firestore.collection(collection).add(instructor.toMap());
   }
   //actualizar instructor//
   Future<void> updateInstructor(InstructorModel instructor) async{
    await _firestore.collection(collection).doc(instructor.id).update(instructor.toMap());
   }

   //eliminar instructor//
   Future<void> deleteInstructor(String id) async{
    await _firestore.collection(collection).doc(id).delete();
   }
    Future<dynamic> getInstructores() async{}
    //cargar los instructores por stream
    Stream<List<InstructorModel>> watchAll(){
      return _firestore
      .collection(collection)
      .orderBy('nombrecompleto')
      .snapshots()
      .map(
        (snap) => snap.docs 
        .map((datos) => InstructorModel.fromMap(datos.data(),datos.id))
        .toList(),
        );

    }
}