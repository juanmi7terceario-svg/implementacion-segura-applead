import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../widgets/app_shell.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _name;
  String _theme = 'system';

  @override
  void initState() {
    super.initState();
    final user = context.read<AppState>().appUser;
    _name = TextEditingController(text: user?.displayName ?? '');
    _theme = user?.themeMode ?? 'system';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().appUser;
    return AppShell(
      title: 'Ajustes',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nombre')),
          const SizedBox(height: 12),
          DropdownButtonFormField(
            value: _theme,
            items: const [
              DropdownMenuItem(value: 'light', child: Text('Claro')),
              DropdownMenuItem(value: 'dark', child: Text('Oscuro')),
              DropdownMenuItem(value: 'system', child: Text('Automático')),
            ],
            onChanged: (v) => setState(() => _theme = v as String),
            decoration: const InputDecoration(labelText: 'Tema'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: user == null
                ? null
                : () async {
                    await context.read<AppState>().saveOnboarding(
                          displayName: _name.text,
                          birthDate: user.birthDate,
                          avatarUrl: user.avatarUrl,
                          themeMode: _theme,
                        );
                  },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
