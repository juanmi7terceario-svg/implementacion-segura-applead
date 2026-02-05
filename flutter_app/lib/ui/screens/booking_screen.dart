import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/appointment.dart';
import '../../repositories/firestore_repository.dart';
import '../../state/app_state.dart';
import '../widgets/app_shell.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final repo = context.read<FirestoreRepository>();
    final appState = context.watch<AppState>();
    final date = DateFormat('yyyy-MM-dd').format(selected);

    return AppShell(
      title: 'Agenda de reservas',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(onPressed: () => setState(() => selected = selected.subtract(const Duration(days: 1))), icon: const Icon(Icons.chevron_left)),
              Text(DateFormat('EEE dd MMM', 'es').format(selected)),
              IconButton(onPressed: () => setState(() => selected = selected.add(const Duration(days: 1))), icon: const Icon(Icons.chevron_right)),
            ],
          ),
          Expanded(
            child: StreamBuilder<List<Appointment>>(
              stream: repo.watchAppointmentsByDate(date),
              builder: (context, snapshot) {
                final items = snapshot.data ?? [];
                if (items.isEmpty) return const Center(child: Text('No hay horarios cargados.'));
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final a = items[i];
                    return Card(
                      color: _statusColor(a.status, context),
                      child: ListTile(
                        title: Text('${a.clientFirstName.isEmpty ? 'Disponible' : a.clientFirstName} • ${a.serviceName.isEmpty ? 'Sin servicio' : a.serviceName}'),
                        subtitle: Text('${a.startHour} - ${a.endHour}\n(${a.durationMin} min)'),
                        isThreeLine: true,
                        trailing: (a.status == SlotStatus.available || a.status == SlotStatus.canceledReleased)
                            ? FilledButton(
                                onPressed: () async {
                                  try {
                                    await repo.reserveSlotAtomically(
                                      uid: appState.firebaseUser!.uid,
                                      serviceId: 'corte_cabello',
                                      date: date,
                                      slotId: a.id,
                                      serviceName: 'Corte de cabello',
                                      durationMin: a.durationMin,
                                      clientName: appState.appUser?.displayName ?? 'Cliente',
                                    );
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Reservación exitosa')),
                                    );
                                  } catch (e) {
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                                  }
                                },
                                child: const Text('Reservar'),
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(SlotStatus status, BuildContext context) {
    return switch (status) {
      SlotStatus.available => Colors.green.shade100,
      SlotStatus.occupied => Colors.red.shade100,
      SlotStatus.blocked => Colors.grey.shade300,
      SlotStatus.delayed => Colors.orange.shade200,
      SlotStatus.reprogrammed => Colors.blue.shade100,
      SlotStatus.canceledReleased => Colors.teal.shade100,
    };
  }
}
