# Santiago's Barbershop – Guía rápida

Esta versión incluye la página de reservas y precios solicitados para Santiago's Barbershop, con agenda diaria editable (reservar, cancelar o cerrar espacios).

## Requisitos previos
- Python 3.10+
- `pip` para instalar dependencias

## Instalación y ejecución local
```bash
pip install -r requirements.txt
flask --app app run --host 0.0.0.0 --port 5000
```
La app quedará disponible en `http://localhost:5000`.

## Cómo usar la agenda
1. Selecciona la fecha en la parte superior (por defecto abre el día de hoy).
2. Revisa los bloques horarios (10:00, 10:40, 11:20, etc.). Cada bloque muestra si está **Disponible**, **Reservado** o **Cerrado**.
3. Para reservar un espacio disponible, elige el horario, escribe el nombre del cliente, selecciona el servicio y pulsa **Reservar**. Se mostrará un mensaje de confirmación en pantalla.
4. Para liberar o cerrar un horario, selecciona el bloque y pulsa **Cancelar** (lo vuelve a Disponible) o **Cerrar** (lo marca como no atendido).
5. Los estados se mantienen mientras la aplicación esté en ejecución (se almacenan en memoria). Reiniciar la app reinicia la agenda.

## Pruebas
```bash
pytest -q
```
Actualmente todas las pruebas unitarias incluidas pasan.
