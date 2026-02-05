import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../state/app_state.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final role = state.appUser?.role ?? UserRole.client;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => context.go('/dashboard'),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(state.appUser?.displayName ?? ''),
              accountEmail: Text(state.appUser?.email ?? ''),
              currentAccountPicture: CircleAvatar(
                child: Text((state.appUser?.firstName ?? '?').substring(0, 1)),
              ),
            ),
            ListTile(title: const Text('Dashboard'), onTap: () => context.go('/dashboard')),
            ListTile(title: const Text('Servicios'), onTap: () => context.go('/services')),
            ListTile(title: const Text('Reservar'), onTap: () => context.go('/booking')),
            ListTile(title: const Text('Ajustes'), onTap: () => context.go('/settings')),
            if (role == UserRole.adminOperativo || role == UserRole.adminTecnico)
              ListTile(title: const Text('Admin Operativo'), onTap: () => context.go('/admin/operativo')),
            if (role == UserRole.adminTecnico)
              ListTile(title: const Text('Admin Técnico'), onTap: () => context.go('/admin/tecnico')),
            ListTile(
              title: const Text('Cerrar sesión'),
              onTap: () async {
                await context.read<AppState>().signOut();
                if (context.mounted) context.go('/auth');
              },
            ),
          ],
        ),
      ),
      body: SafeArea(child: child),
    );
  }
}
