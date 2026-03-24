import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:proyecto_guia4/data/models/elemento_model.dart';


class ElementoRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collection = 'ambientesena_elementos';

  // Lista todos los elementos
  Future<List<ElementoModel>> getAll() async {
    final snapshot =
        await _firestore.collection(collection).orderBy('Nombre').get();
    return snapshot.docs
        .map((doc) => ElementoModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // Obtener un elemento por id
  Future<ElementoModel?> getById(String id) async {
    final doc = await _firestore.collection(collection).doc(id).get();
    if (!doc.exists) return null;
    return ElementoModel.fromMap(doc.data()!, doc.id);
  }

  // Agregar elemento
  Future<String> addElemento(ElementoModel elemento) async {
    final data ={
      ...elemento.toMap(),
      'asignado': elemento.asignado,
      'asignadoAInstructorId':elemento.asignadoAInstructorId,
      'cuentadanteActivoId':elemento.cuentadanteActivoId,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at':FieldValue.serverTimestamp(),
    };
    final ref = await _firestore.collection(collection).add(data);
    return ref.id;
  }

  // Actualizar elemento
  Future<void> updateElemento(ElementoModel elemento) async {
    final data = {
      ...elemento.toMap(),
      'updated_at': FieldValue.serverTimestamp(),
    };
    await _firestore
        .collection(collection).doc(elemento.id).update(data);
  }

  // Eliminar elemento y retornar publicId para borrar imagen
  Future<String?> deleteAndReturnPublicId(String id) async {
    final docRef =  _firestore.collection(collection).doc(id);
    final snap = await docRef.get();
    if (!snap.exists){ return null;}
    final data = snap.data()!;
    final publicId = data['public_id'] as String?;
    await docRef.delete();
    return publicId;
  }

  // Eliminar documento
  Future<void> delete(String id) async {
    await _firestore.collection(collection).doc(id).delete();
  }

  // Stream de todos los elementos
  Stream<List<ElementoModel>> watchAll({String? ambienteId}) {
    Query<Map<String,dynamic>> query = _firestore.collection(collection);
    if( ambienteId != null && ambienteId.isNotEmpty) {
      query = query.where('ambiente_id', isEqualTo: ambienteId);
    }
    query = query.orderBy('nombre');
    return query.snapshots().map(
      (snap) =>
      snap.docs.map((d) => ElementoModel.fromMap(d.data(),d.id)).toList(),
    );
  }
//AQUIIIIIIII//
  // Stream de elementos disponibles (no asignados)
  Stream<List<ElementoModel>> watchDisponibles({String? ambienteId}) {
    Query<Map<String, dynamic>> query = _firestore.collection(collection).where('asignado',isEqualTo: false);
    if(ambienteId != null && ambienteId.isNotEmpty){
      query = query.where('ambiente_id', isEqualTo: ambienteId);
    }
    return query.snapshots().map(
      (snap) => snap.docs.map((d) => ElementoModel.fromMap(d.data(), d.id)).toList(),
    );
   
  }

  // Stream de elementos asignados a un instructor
  Stream<List<ElementoModel>> watchAsignadosAInstructor(String instructorId) {
    final query =_firestore
    .collection(collection)
    .where('asignadoAInstructorId', isEqualTo: instructorId);
    return query.snapshots().map(
      (snap) => snap.docs.map((d) => ElementoModel.fromMap(d.data(), d.id)).toList(),
    );
  }

  // Marcar elemento como asignado
  Future<void> marcarAsignado({
    required ElementoModel elemento,
    required String instructorId,
    required String cuentadanteId,
  }) async {
    await _firestore.collection(collection).doc(elemento.id).update({
      'asignado': true,
      'asignadoAInstructor': instructorId,
      'cuentadanteActivoId': cuentadanteId,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  // Desmarcar elemento como asignado
  Future<void> desmarcarAsignado(String elementoId) async {
    await _firestore.collection(collection).doc(elementoId).update({
      'asignado': false,
      'asignadoAInstructorId': null,
      'cuentadanteActivoId': null,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }
}