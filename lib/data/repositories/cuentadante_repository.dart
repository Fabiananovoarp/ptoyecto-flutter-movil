import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:proyecto_guia4/data/models/cuentadante_model.dart';


class CuentadanteRepository {
  final FirebaseFirestore _firestore;
  final String cuentadanteCollection;
  final String elementosCollection;

  CuentadanteRepository(
    this._firestore, {
    this.cuentadanteCollection = 'cuentadantes',
    this.elementosCollection = 'elementos',
  });

  // streams
  Stream<List<CuentadanteModel>> watchAll({String? estado}) {
    Query<Map<String, dynamic>> query = _firestore.collection(
      cuentadanteCollection,
    );
    if (estado != null && estado.isNotEmpty) {
      query = query.where('Estado', isEqualTo: estado);
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => CuentadanteModel.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  // cuentadantes por instructor
  Stream<List<CuentadanteModel>> watchByInstructor(
    String? instructorId, {
    String? estado,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(cuentadanteCollection)
        .where('instructor_id', isEqualTo: instructorId);

    if (estado != null && estado.isNotEmpty) {
      query = query.where('Estado', isEqualTo: estado);
    }

    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => CuentadanteModel.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  // cuentadantes por elemento
  Stream<List<CuentadanteModel>> watchByElemento(
    String elementoId, {
    String? estado,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(cuentadanteCollection)
        .where('elementoId', isEqualTo: elementoId);

    if (estado != null && estado.isNotEmpty) {
      query = query.where('Estado', isEqualTo: estado);
    }

    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => CuentadanteModel.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  // CRUD
  Future<String> createCuentadante(CuentadanteModel cuentadante) async {
    final ref = await _firestore
        .collection(cuentadanteCollection)
        .add(cuentadante.toMap());
    return ref.id;
  }

  Future<void> updateCuentadante(CuentadanteModel cuentadante) async {
    await _firestore
        .collection(cuentadanteCollection)
        .doc(cuentadante.id)
        .update(cuentadante.toMap());
  }

  //void no retorna ningun valor
  Future<void> deleteCuentadante(String cuentadanteId) async {
    await _firestore
        .collection(cuentadanteCollection)
        .doc(cuentadanteId)
        .delete();
  }

  //asignar elementos a cuentadante
  Future<AssignManyResult> assignMany({
    required String instructorId,
    required List<String> elementoId,
    String? observacion,
    String? instructorNombre,
    Map<String, String>? elementoNombreById,
    String? createdBy,
  }) async {
    final createdIds = <String>[];
    final conflicts = <String>[];

    await _firestore.runTransaction((tx) async {
      final Map<String, DocumentSnapshot> elementoSnaps = {};

      //LECTURA DE ELEMENTO
      for (final elementoId in elementoId) {
        final elementoRef = _firestore
            .collection(elementosCollection)
            .doc(elementoId);
        final snap = await tx.get(elementoRef);
        elementoSnaps[elementoId] = snap;

        //validaciones
        for (final entry in elementoSnaps.entries) {
          final snap = entry.value;
          final data = snap.data() as Map<String, dynamic>?;
          final bool asignado = data?['asignado'] as bool? ?? false;

          if (!snap.exists || asignado) {
            conflicts.add(entry.key);
          }
        }

        //escritura
        for (final entry in elementoSnaps.entries) {
          if (conflicts.contains(entry.key)) continue;
          final elementoId = entry.key;
          final elementoRef = _firestore
              .collection(elementosCollection)
              .doc(elementoId);

          final cuentadanteRef = _firestore
              .collection(cuentadanteCollection)
              .doc();
          tx.set(cuentadanteRef, {
            'Observacion': observacion ?? '',
            'FechaAsignacion': FieldValue.serverTimestamp(),
            'Estado': 'asignao',
            'FechaDevolucion': null,
            'instructor_id': instructorId,
            'elemento_id': elementoId,
            'instructor_nombre': instructorNombre,
            'elemento_nombre': elementoNombreById?[elementoId],
            'acta_url': null,
            'acta_public_id': null,
            'created_at': FieldValue.serverTimestamp(),
            'update_at': FieldValue.serverTimestamp(),
            'created_by': createdBy,
          });
          tx.update(elementoRef, {
            'asignado': true,
            'asignadoAInstructorId': instructorId,
            'cuentadanteActivoId': cuentadanteRef.id,
            'update_at ': FieldValue.serverTimestamp(),
          });
          createdIds.add(cuentadanteRef.id);
        }
      }
    });
    return AssignManyResult(createdIds: createdIds, conflicts: conflicts);
  }

  //DEVOLUCION DE ELEMENTOS
  Future<void> devolverElemento(String elementoId) async {
    await _firestore.runTransaction((tx) async {
      final elementoRef = _firestore
          .collection(elementosCollection)
          .doc(elementoId);
      final elementoSnap = await tx.get(elementoRef);
      if (!elementoSnap.exists) return;
      final activoId = elementoSnap.data()?['cuentadanteActivoId'] as String?;

      if (activoId == null) return;

      final cuentadanteRef = _firestore
          .collection(cuentadanteCollection)
          .doc(activoId);

      final cuentadanteSnap = await tx.get(cuentadanteRef);
      if (!cuentadanteSnap.exists) return;

      tx.update(cuentadanteRef, {
        'Estado': 'devuelto',
        'FechaDevolucion': FieldValue.serverTimestamp(),
        'update_at': FieldValue.serverTimestamp(),
      });

      tx.update(elementoRef, {
        'asignado': false,
        'asignadoAInstructorId': null,
        'update_at': FieldValue.serverTimestamp(),
      });
    });
  }
}

//clase asignamyresult
class AssignManyResult{
  final List<String> createdIds;
  final List<String> conflicts;
  
  AssignManyResult({
    required this.createdIds,
    required this.conflicts

  });
}