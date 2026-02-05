import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../repositories/firestore_repository.dart';
import '../widgets/app_shell.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<FirestoreRepository>();
    return AppShell(
      title: 'Servicios',
      child: Stack(
        children: [
          StreamBuilder(
            stream: repo.watchServices(),
            builder: (context, snapshot) {
              final services = snapshot.data ?? [];
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final s = services[index];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(s.name, style: Theme.of(context).textTheme.titleLarge),
                      subtitle: Text('${s.description}\nQ ${s.basePrice.toStringAsFixed(0)} • ${s.durationMin} min'),
                      isThreeLine: true,
                      onTap: () => showModalBottomSheet(
                        context: context,
                        builder: (_) => Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.name, style: Theme.of(context).textTheme.headlineSmall),
                              Text(s.description),
                              Text('Precio vigente Q${s.basePrice.toStringAsFixed(0)}'),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(onPressed: () => context.go('/booking'), child: const Text('Reservar')),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: FilledButton(
              onPressed: () => context.go('/booking'),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text('Reservar'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
