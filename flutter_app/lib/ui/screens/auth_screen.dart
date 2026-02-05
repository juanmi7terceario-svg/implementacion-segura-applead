import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.content_cut, size: 88),
              const SizedBox(height: 20),
              Text("Santiago's Barbershop", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: state.loading ? null : () => context.read<AppState>().signInGoogle(),
                icon: const Icon(Icons.login),
                label: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Continuar con Google'),
                ),
              ),
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(state.error!, style: const TextStyle(color: Colors.red)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
