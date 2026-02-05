import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  DateTime? _birthDate;
  String _themeMode = 'system';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Personalización inicial')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nombre a mostrar')),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime(1990),
                firstDate: DateTime(1930),
                lastDate: DateTime.now(),
              );
              if (date != null) setState(() => _birthDate = date);
            },
            child: Text(_birthDate == null ? 'Fecha de nacimiento' : _birthDate!.toIso8601String().split('T').first),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'light', label: Text('Claro')),
              ButtonSegment(value: 'dark', label: Text('Oscuro')),
              ButtonSegment(value: 'system', label: Text('Automático')),
            ],
            selected: {_themeMode},
            onSelectionChanged: (value) => setState(() => _themeMode = value.first),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () async {
              if (_name.text.trim().isEmpty || _birthDate == null) return;
              await context.read<AppState>().saveOnboarding(
                    displayName: _name.text.trim(),
                    birthDate: _birthDate!,
                    avatarUrl: '',
                    themeMode: _themeMode,
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Bienvenido, ${_name.text.split(' ').first}')),
                );
                context.go('/dashboard');
              }
            },
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Guardar y continuar'),
            ),
          ),
        ],
      ),
    );
  }
}
