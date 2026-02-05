const admin = require('firebase-admin');
const functions = require('firebase-functions');

admin.initializeApp();

exports.notifyReleasedSlot = functions.firestore
  .document('notifications/{id}')
  .onCreate(async (snap) => {
    const data = snap.data();
    if (data.type !== 'slot_released') return null;

    await admin.messaging().send({
      topic: 'all_users',
      notification: {
        title: 'Santiago\'s Barbershop',
        body: data.body,
      },
      data: {
        deepLink: `barbershop://booking?slotId=${data.slotId}&date=${data.date}`,
        slotId: data.slotId,
        date: data.date,
      },
    });
    return null;
  });

exports.shiftDayAppointments = functions.https.onCall(async (request) => {
  const { date, fromTime, shiftMin, actorUid } = request.data;
  const db = admin.firestore();
  const snapshot = await db
    .collection('appointments')
    .where('date', '==', date)
    .orderBy('startHour')
    .get();

  const batch = db.batch();
  snapshot.docs.forEach((doc) => {
    const a = doc.data();
    if (a.startHour >= fromTime && ['occupied', 'delayed', 'reprogrammed'].includes(a.status)) {
      const newStart = addMinutes(a.startHour, shiftMin);
      const newEnd = addMinutes(a.endHour, shiftMin);
      batch.update(doc.ref, { startHour: newStart, endHour: newEnd, status: 'reprogrammed' });
      batch.set(db.collection('audit_logs').doc(), {
        action: 'shift_appointment',
        actorUid,
        entityId: doc.id,
        previousStart: a.startHour,
        newStart,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
  });
  await batch.commit();
  return { ok: true };
});

function addMinutes(hhmm, add) {
  const [h, m] = hhmm.split(':').map(Number);
  const total = h * 60 + m + add;
  const nh = String(Math.floor(total / 60)).padStart(2, '0');
  const nm = String(total % 60).padStart(2, '0');
  return `${nh}:${nm}`;
}
