import 'package:flutter/material.dart';

import '../widgets/app_shell.dart';

class AdminOperativoScreen extends StatelessWidget {
  const AdminOperativoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Panel Admin Operativo',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          ListTile(title: Text('Gestionar horarios y apertura/cierre de días')),
          ListTile(title: Text('Bloquear horas y liberar cupos')),
          ListTile(title: Text('Cancelar citas con causa y marcar no show')),
          ListTile(title: Text('Reprogramación masiva del día (+10/+20/+30)')),
          ListTile(title: Text('Desplazar citas por retraso y notificar afectados')),
        ],
      ),
    );
  }
}

class AdminTecnicoScreen extends StatelessWidget {
  const AdminTecnicoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Panel Admin Técnico',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          ListTile(title: Text('Configuración de catálogos y promociones')),
          ListTile(title: Text('Parámetros de negocio y flags')),
          ListTile(title: Text('Plantillas de notificaciones FCM + deep links')),
          ListTile(title: Text('Diagnóstico de sincronización')),
          ListTile(title: Text('Logs operativos y métricas básicas')),
        ],
      ),
    );
  }
}
