import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../repositories/firestore_repository.dart';
import '../../state/app_state.dart';
import '../widgets/app_shell.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final repo = context.read<FirestoreRepository>();
    final user = appState.appUser;

    return AppShell(
      title: 'Inicio',
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hola, ${user?.firstName ?? ''}', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder(
                stream: repo.watchActiveReservationForUser(appState.firebaseUser?.uid ?? ''),
                builder: (context, snapshot) {
                  final current = snapshot.data;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: current == null
                          ? const Text('No tienes reservación activa.')
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tu reservación actual'),
                                Text(current.serviceName, style: Theme.of(context).textTheme.titleLarge),
                                Text('${current.startHour} - ${current.endHour} (${current.durationMin} min)'),
                                const SizedBox(height: 12),
                                FilledButton(
                                  onPressed: () => context.go('/booking'),
                                  child: const Text('Ver agenda'),
                                ),
                              ],
                            ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.go('/services'),
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('Reservar ahora'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
