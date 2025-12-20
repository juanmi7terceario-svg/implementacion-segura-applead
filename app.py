from datetime import date
from flask import Flask, redirect, render_template, request, url_for

app = Flask(__name__)
app.config['SECRET_KEY'] = 'citas-seguras'

SERVICIOS = [
    {"nombre": "Corte de cabello", "precio": "Q50", "descripcion": "Estilo clásico o moderno, lavado ligero incluido."},
    {"nombre": "Corte + Barba", "precio": "Q70", "descripcion": "Perfilado con toalla caliente; precio puede variar según barba."},
    {"nombre": "Corte + Mask / Cejas + Mascarilla", "precio": "Q60", "descripcion": "Renueva piel y contorno de cejas; incluye mascarilla relajante."},
]

HORARIOS_BASE = [
    "10:00", "10:40", "11:20", "12:00", "12:40", "13:20",
    "15:00", "15:40", "16:20", "17:00", "18:00", "19:00",
]

ESTADOS = {"DISPONIBLE": "Disponible", "RESERVADO": "Reservado", "CERRADO": "Cerrado"}

agenda = {}


def obtener_agenda(dia: str):
    if dia not in agenda:
        agenda[dia] = [
            {
                "hora": h,
                "estado": ESTADOS["CERRADO"] if h == "19:00" else ESTADOS["DISPONIBLE"],
                "cliente": "",
                "servicio": "",
            }
            for h in HORARIOS_BASE
        ]
    return agenda[dia]


@app.route('/')
def home():
    dia_seleccionado = request.args.get('dia', date.today().isoformat())
    slots = obtener_agenda(dia_seleccionado)
    mensaje = request.args.get('mensaje')
    error = request.args.get('error')
    return render_template(
        'index.html',
        servicios=SERVICIOS,
        dia=dia_seleccionado,
        horarios=slots,
        mensaje=mensaje,
        error=error,
    )


@app.post('/reserva')
def gestionar_reserva():
    dia = request.form.get('dia') or date.today().isoformat()
    hora = request.form.get('hora')
    accion = request.form.get('accion', 'reservar')
    nombre_cliente = (request.form.get('cliente') or '').strip()
    servicio = (request.form.get('servicio') or '').strip()

    if not hora:
        return redirect(url_for('home', dia=dia, error='Selecciona un horario.'))

    slots = obtener_agenda(dia)
    slot = next((item for item in slots if item['hora'] == hora), None)
    if not slot:
        return redirect(url_for('home', dia=dia, error='Horario no encontrado.'))

    if accion == 'reservar':
        if slot['estado'] != ESTADOS['DISPONIBLE']:
            return redirect(url_for('home', dia=dia, error='Ese horario ya no está disponible.'))
        if not nombre_cliente:
            return redirect(url_for('home', dia=dia, error='Indica el nombre de quien asiste.'))
        slot['estado'] = ESTADOS['RESERVADO']
        slot['cliente'] = nombre_cliente
        slot['servicio'] = servicio or 'Servicio por definir'
        mensaje = f"Reserva confirmada para {nombre_cliente} a las {hora}."
        return redirect(url_for('home', dia=dia, mensaje=mensaje))

    if accion == 'cancelar':
        slot['estado'] = ESTADOS['DISPONIBLE']
        slot['cliente'] = ''
        slot['servicio'] = ''
        mensaje = f"Se liberó el horario de las {hora}."
        return redirect(url_for('home', dia=dia, mensaje=mensaje))

    if accion == 'cerrar':
        slot['estado'] = ESTADOS['CERRADO']
        slot['cliente'] = ''
        slot['servicio'] = ''
        mensaje = f"Marcaste {hora} como cerrado."
        return redirect(url_for('home', dia=dia, mensaje=mensaje))

    return redirect(url_for('home', dia=dia, error='Acción no reconocida.'))


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
