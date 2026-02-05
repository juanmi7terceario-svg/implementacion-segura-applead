enum SlotStatus { available, occupied, blocked, delayed, reprogrammed, canceledReleased }

class Appointment {
  const Appointment({
    required this.id,
    required this.slotId,
    required this.date,
    required this.startHour,
    required this.endHour,
    required this.durationMin,
    required this.status,
    required this.serviceName,
    required this.clientName,
    required this.clientFirstName,
    required this.clientUid,
  });

  final String id;
  final String slotId;
  final String date;
  final String startHour;
  final String endHour;
  final int durationMin;
  final SlotStatus status;
  final String serviceName;
  final String clientName;
  final String clientFirstName;
  final String clientUid;

  factory Appointment.fromMap(String id, Map<String, dynamic> map) => Appointment(
        id: id,
        slotId: map['slotId'] as String? ?? '',
        date: map['date'] as String? ?? '',
        startHour: map['startHour'] as String? ?? '',
        endHour: map['endHour'] as String? ?? '',
        durationMin: map['durationMin'] as int? ?? 0,
        status: SlotStatus.values.firstWhere(
          (s) => s.name == map['status'],
          orElse: () => SlotStatus.available,
        ),
        serviceName: map['serviceName'] as String? ?? '',
        clientName: map['clientName'] as String? ?? '',
        clientFirstName: map['clientFirstName'] as String? ?? '',
        clientUid: map['clientUid'] as String? ?? '',
      );
}
