# Santiago's Barbershop Mobile App (Flutter + Firebase)

Implementación completa base para Android/iOS con Flutter + Firebase, enfocada en accesibilidad para tercera edad, flujo corto de reserva y sincronización en tiempo real.

## 1) Arquitectura incluida

- **Frontend:** Flutter (Material 3) con tipografía aumentada, botones grandes y navegación mínima.
- **Backend:** Firebase Authentication (Google Sign-In), Cloud Firestore, Firebase Cloud Messaging.
- **Roles:**
  - `client`
  - `adminOperativo` (2 dueños)
  - `adminTecnico` (desarrollador)
- **Seguridad:** reglas Firestore por rol en `firebase/firestore.rules`.
- **Concurrencia:** reserva con transacción en `FirestoreRepository.reserveSlotAtomically`.
- **Auditoría:** colección `audit_logs`.

## 2) Estructura de colecciones Firestore

- `users/{uid}`: perfil, rol, tema, fecha nacimiento.
- `services/{id}`: catálogo editable, duración, rango de precio.
- `appointments/{id}`: agenda diaria por slot, estado, cliente, servicio.
- `business_config/{id}`: parámetros dinámicos del negocio/promoción.
- `notifications/{id}`: mensajes operativos y cupos liberados.
- `audit_logs/{id}`: trazabilidad de operaciones.

## 3) Estados de slot

`available`, `occupied`, `blocked`, `delayed`, `reprogrammed`, `canceledReleased`.

## 4) Configuración local paso a paso

1. Instalar Flutter estable (>=3.22) y Firebase CLI.
2. Entrar a `flutter_app/`.
3. Ejecutar:
   ```bash
   flutter pub get
   flutterfire configure
   ```
4. Android:
   - habilitar SHA-1/SHA-256 del keystore en Firebase.
   - agregar intent filter deep link (`barbershop://booking`) en `AndroidManifest.xml`.
5. iOS:
   - agregar `GoogleService-Info.plist`.
   - configurar URL schemes de Google Sign-In y deep links (`barbershop`).
6. Activar servicios en Firebase Console:
   - Authentication > Google provider.
   - Firestore (modo producción).
   - Cloud Messaging.

## 5) Despliegue de reglas/índices

Desde raíz:

```bash
firebase deploy --only firestore:rules --project <tu-proyecto>
firebase deploy --only firestore:indexes --project <tu-proyecto>
```

## 6) Carga de datos semilla

Usar `firebase/seed_data.json` con script propio o extensión Firestore Import.

Incluye:
- 3 usuarios admin requeridos.
- servicios promoción diciembre:
  - Corte cabello Q50
  - Corte y barba Q70 (rango configurable)
  - Corte y mascarilla Q60
  - Cejas y mascarilla Q60
- ejemplo de agenda inicial.

## 7) Notificaciones cupo liberado (accionables)

- Cloud Function `notifyReleasedSlot` escucha `notifications/{id}`.
- Envía push al topic `all_users` con `deepLink` y `slotId`.
- Al tocar notificación, app abre pantalla de reserva con slot preseleccionado (pendiente conectar handler de deep link según paquete elegido en producción).

## 8) Reprogramación masiva por retrasos

Cloud Function callable `shiftDayAppointments`:
- recibe fecha, hora de inicio afectada y minutos de desplazamiento.
- mueve citas del día hacia adelante.
- marca estado `reprogrammed`.
- registra auditoría.

## 9) Publicación Android/iOS (checklist)

- íconos, splash, nombres finales, política privacidad, soporte.
- firmar app bundle Android (`.aab`).
- configurar `Runner` release para iOS + certificados.
- pruebas TestFlight/Internal testing antes de producción.

## 10) Pruebas manuales críticas recomendadas

1. Login Google y onboarding obligatorio.
2. Edición de perfil/tema en ajustes.
3. Reserva de slot disponible.
4. Intento de doble reserva con mismo usuario (debe bloquear).
5. Dos usuarios reservando mismo slot simultáneamente (uno gana, otro recibe error).
6. Cancelación cliente bajo política.
7. Liberación de cupo por admin + push global.
8. Reprogramación masiva del día + auditoría.
9. Validación visual calendario por colores de estado.

## 11) Estado actual del entregable

Queda una base funcional end-to-end, lista para completar branding final, configuración de IDs reales Firebase, handlers definitivos de deep links y ajustes visuales de producción.
