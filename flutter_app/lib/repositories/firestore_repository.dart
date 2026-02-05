import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../models/appointment.dart';
import '../models/app_user.dart';
import '../models/service_item.dart';

class FirestoreRepository {
  FirestoreRepository(this._db);

  final FirebaseFirestore _db;
  final _uuid = const Uuid();

  Stream<AppUser?> watchUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.data()!, doc.id);
    });
  }

  Future<void> upsertUser(AppUser user) {
    return _db.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Stream<List<ServiceItem>> watchServices() {
    return _db.collection('services').where('active', isEqualTo: true).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => ServiceItem.fromMap(doc.id, doc.data())).toList(),
        );
  }

  Stream<List<Appointment>> watchAppointmentsByDate(String date) {
    return _db
        .collection('appointments')
        .where('date', isEqualTo: date)
        .orderBy('startHour')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((d) => Appointment.fromMap(d.id, d.data())).toList());
  }

  Stream<Appointment?> watchActiveReservationForUser(String uid) {
    return _db
        .collection('appointments')
        .where('clientUid', isEqualTo: uid)
        .where('status', whereIn: ['occupied', 'delayed', 'reprogrammed'])
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      final d = snapshot.docs.first;
      return Appointment.fromMap(d.id, d.data());
    });
  }

  Future<void> reserveSlotAtomically({
    required String uid,
    required String serviceId,
    required String date,
    required String slotId,
    required String serviceName,
    required int durationMin,
    required String clientName,
  }) async {
    final appointmentRef = _db.collection('appointments').doc(slotId);
    final auditRef = _db.collection('audit_logs').doc(_uuid.v4());

    final alreadyReserved = await _db
        .collection('appointments')
        .where('clientUid', isEqualTo: uid)
        .where('status', whereIn: ['occupied', 'delayed', 'reprogrammed'])
        .limit(1)
        .get();
    if (alreadyReserved.docs.isNotEmpty) {
      throw Exception('Ya tienes una reservación activa.');
    }

    await _db.runTransaction((tx) async {
      final slotDoc = await tx.get(appointmentRef);
      if (!slotDoc.exists) {
        throw Exception('El slot seleccionado ya no existe.');
      }
      final data = slotDoc.data()!;
      if (data['status'] != 'available' && data['status'] != 'canceledReleased') {
        throw Exception('Ese horario ya no está disponible.');
      }

      tx.update(appointmentRef, {
        'clientUid': uid,
        'clientName': clientName,
        'clientFirstName': clientName.split(' ').first,
        'serviceId': serviceId,
        'serviceName': serviceName,
        'durationMin': durationMin,
        'status': 'occupied',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      tx.set(auditRef, {
        'actorUid': uid,
        'action': 'reserve_slot',
        'entityId': slotId,
        'date': date,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> cancelMyReservation({required String appointmentId, required String uid}) async {
    final appointmentRef = _db.collection('appointments').doc(appointmentId);
    final auditRef = _db.collection('audit_logs').doc(_uuid.v4());

    await _db.runTransaction((tx) async {
      final slotDoc = await tx.get(appointmentRef);
      final data = slotDoc.data();
      if (data == null) throw Exception('Cita no encontrada.');
      if (data['clientUid'] != uid) throw Exception('No puedes cancelar citas de otros usuarios.');

      tx.update(appointmentRef, {
        'status': 'canceledReleased',
        'cancelledBy': uid,
        'cancelledAt': FieldValue.serverTimestamp(),
        'clientUid': '',
        'clientName': '',
        'clientFirstName': '',
      });
      tx.set(auditRef, {
        'actorUid': uid,
        'action': 'cancel_my_reservation',
        'entityId': appointmentId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
