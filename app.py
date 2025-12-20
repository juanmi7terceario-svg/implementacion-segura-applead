from flask import Flask, render_template_string

app = Flask(__name__)

HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang=\"es\">
<head>
    <meta charset=\"UTF-8\">
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">
    <title>Santiago's Barbershop</title>
    <style>
        :root {
            --primary: #1f2937;
            --accent: #eab308;
            --bg: #0f172a;
            --card: #111827;
            --text: #e5e7eb;
            --muted: #9ca3af;
            --success: #10b981;
            --danger: #ef4444;
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: 'Segoe UI', Tahoma, sans-serif;
            background: radial-gradient(circle at 20% 20%, rgba(234, 179, 8, 0.08), transparent 30%),
                        radial-gradient(circle at 80% 0%, rgba(234, 179, 8, 0.12), transparent 35%),
                        var(--bg);
            color: var(--text);
            min-height: 100vh;
        }
        header {
            padding: 28px 22px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            max-width: 1080px;
            margin: 0 auto;
        }
        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 700;
            letter-spacing: 0.5px;
            font-size: 1.1rem;
        }
        .brand span {
            color: var(--accent);
        }
        .cta {
            padding: 12px 18px;
            border-radius: 999px;
            background: var(--accent);
            color: #0f172a;
            font-weight: 700;
            text-decoration: none;
            box-shadow: 0 10px 30px rgba(234, 179, 8, 0.3);
        }
        .hero {
            max-width: 1080px;
            margin: 0 auto;
            padding: 40px 22px 10px;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 28px;
            align-items: center;
        }
        .hero-text h1 {
            font-size: clamp(32px, 5vw, 46px);
            margin: 0 0 14px;
            line-height: 1.1;
        }
        .hero-text p {
            margin: 0 0 18px;
            color: var(--muted);
        }
        .tag {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 12px;
            border-radius: 10px;
            background: rgba(234, 179, 8, 0.1);
            color: var(--accent);
            font-weight: 600;
            margin-bottom: 12px;
        }
        .card {
            background: var(--card);
            border: 1px solid rgba(255, 255, 255, 0.04);
            border-radius: 16px;
            padding: 18px;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.35);
        }
        .services {
            max-width: 1080px;
            margin: 18px auto;
            padding: 0 22px;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
            gap: 16px;
        }
        .service-price {
            color: var(--accent);
            font-weight: 800;
            font-size: 1.4rem;
        }
        .schedule {
            max-width: 1080px;
            margin: 26px auto 48px;
            padding: 0 22px;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
            gap: 18px;
        }
        .schedule table {
            width: 100%;
            border-collapse: collapse;
        }
        .schedule th, .schedule td {
            padding: 12px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
            text-align: left;
        }
        .schedule th {
            text-transform: uppercase;
            font-size: 12px;
            letter-spacing: 0.7px;
            color: var(--muted);
        }
        .status {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 6px 10px;
            border-radius: 10px;
            font-weight: 700;
            font-size: 0.85rem;
        }
        .status.free {
            background: rgba(16, 185, 129, 0.12);
            color: var(--success);
            border: 1px solid rgba(16, 185, 129, 0.2);
        }
        .status.busy {
            background: rgba(239, 68, 68, 0.12);
            color: var(--danger);
            border: 1px solid rgba(239, 68, 68, 0.2);
        }
        .legend {
            display: flex;
            gap: 12px;
            flex-wrap: wrap;
            margin-top: 12px;
            color: var(--muted);
        }
        .note {
            max-width: 1080px;
            margin: 0 auto 48px;
            padding: 0 22px;
        }
        .note p {
            color: var(--muted);
        }
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after { animation-duration: 0.01ms !important; }
        }
    </style>
</head>
<body>
    <header>
        <div class=\"brand\">✂️ <span>Santiago's</span> Barbershop</div>
        <a class=\"cta\" href=\"https://wa.me/50200000000\" aria-label=\"Agendar por WhatsApp\">Reservar por WhatsApp</a>
    </header>

    <section class=\"hero\">
        <div class=\"hero-text\">
            <div class=\"tag\">Agenda fácil • Ideal para todas las edades</div>
            <h1>Agenda tus cortes, barba y cuidados en segundos.</h1>
            <p>Precios fijos todo diciembre y un calendario siempre visible para que nadie pierda su espacio. Pensado para clientes nuevos, frecuentes y de la tercera edad.</p>
            <div class=\"legend\">
                <span class=\"status free\">Disponible</span>
                <span class=\"status busy\">Reservado</span>
            </div>
        </div>
        <div class=\"card\">
            <h3>Servicios destacados</h3>
            <ul style=\"list-style:none;padding:0;margin:10px 0;\">
            {% for service in services %}
                <li style=\"margin-bottom:12px;\">
                    <div style=\"display:flex;justify-content:space-between;align-items:center;\">
                        <strong>{{ service.name }}</strong>
                        <span class=\"service-price\">Q{{ service.price }}</span>
                    </div>
                    <p style=\"margin:6px 0 0;color:var(--muted);\">{{ service.description }}</p>
                </li>
            {% endfor %}
            </ul>
            <p style=\"margin:12px 0 0;color:var(--muted);\">Promoción válida todo diciembre.</p>
        </div>
    </section>

    <section class=\"services\">
        {% for service in services %}
        <div class=\"card\">
            <div style=\"display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;\">
                <h3 style=\"margin:0;\">{{ service.name }}</h3>
                <span class=\"service-price\">Q{{ service.price }}</span>
            </div>
            <p style=\"margin:0;color:var(--muted);\">{{ service.description }}</p>
            <p style=\"margin:8px 0 0;color:var(--muted);font-size:0.9rem;\">Duración estimada: {{ service.duration }}</p>
        </div>
        {% endfor %}
    </section>

    <section class=\"schedule\">
        <div class=\"card\">
            <div style=\"display:flex;justify-content:space-between;align-items:center;\">
                <h3 style=\"margin:0;\">Agenda del día</h3>
                <span style=\"color:var(--muted);font-size:0.95rem;\">{{ schedule.day }}</span>
            </div>
            <table aria-label=\"Tabla de horarios del día\">
                <thead>
                    <tr><th>Hora</th><th>Cliente</th><th>Estado</th></tr>
                </thead>
                <tbody>
                    {% for slot in schedule.slots %}
                    <tr>
                        <td>{{ slot.time }}</td>
                        <td>{{ slot.client }}</td>
                        <td>
                            {% if slot.available %}
                                <span class=\"status free\">Libre</span>
                            {% else %}
                                <span class=\"status busy\">Reservado</span>
                            {% endif %}
                        </td>
                    </tr>
                    {% endfor %}
                </tbody>
            </table>
            <p style=\"margin:12px 0 0;color:var(--muted);\">Si alguien cancela, solo marca el espacio como libre y comparte el enlace. Tus clientes podrán elegir la hora disponible al instante.</p>
        </div>

        <div class=\"card\">
            <h3 style=\"margin-top:0;\">¿Cómo funciona?</h3>
            <ol style=\"padding-left:18px;color:var(--muted);\">
                <li>El barbero actualiza los horarios desde su móvil o laptop.</li>
                <li>Los clientes ven las horas libres y reservan sin llamar.</li>
                <li>En caso de cancelación, se libera el espacio y otra persona puede tomarlo.</li>
            </ol>
            <div class=\"card\" style=\"background:rgba(255,255,255,0.02);border-style:dashed;margin-top:12px;\">
                <strong>Tip para clientes mayores:</strong>
                <p style=\"color:var(--muted);margin:6px 0 0;\">Solo toca el botón amarillo de WhatsApp, escribe la hora que prefieres y listo.</p>
            </div>
        </div>
    </section>

    <div class=\"note\">
        <h3>Todo diciembre con precios claros</h3>
        <p>Los montos incluyen corte, barba y mascarillas según tu elección. Si necesitas reagendar, abre esta página y elige cualquier espacio libre. ¡Nos vemos en Santiago's Barbershop!</p>
    </div>
</body>
</html>
"""

SERVICES = [
    {
        "name": "Corte clásico",
        "price": 50,
        "description": "Corte de cabello preciso y estilizado.",
        "duration": "30 minutos",
    },
    {
        "name": "Corte + barba",
        "price": 70,
        "description": "Perfilado de barba y corte coordinado.",
        "duration": "50 minutos",
    },
    {
        "name": "Corte + mask",
        "price": 60,
        "description": "Corte con mascarilla facial relajante.",
        "duration": "45 minutos",
    },
    {
        "name": "Cejas + mascarilla",
        "price": 60,
        "description": "Aseo de cejas y mascarilla para la piel.",
        "duration": "25 minutos",
    },
]

SCHEDULE = {
    "day": "Sábado 20 de diciembre",
    "slots": [
        {"time": "10:00", "client": "José Miguel", "available": False},
        {"time": "10:40", "client": "Carlos Per", "available": False},
        {"time": "11:20", "client": "Adrián", "available": False},
        {"time": "12:00", "client": "Noe Morales", "available": False},
        {"time": "12:40", "client": "Diego Ugart", "available": False},
        {"time": "13:20", "client": "Aromba", "available": False},
        {"time": "15:00", "client": "Disponible", "available": True},
        {"time": "15:40", "client": "Disponible", "available": True},
        {"time": "16:20", "client": "Disponible", "available": True},
        {"time": "17:00", "client": "Disponible", "available": True},
        {"time": "18:00", "client": "Disponible", "available": True},
        {"time": "19:00", "client": "Cerrado", "available": False},
    ],
}

@app.route("/")
def home():
    return render_template_string(HTML_TEMPLATE, services=SERVICES, schedule=SCHEDULE)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
