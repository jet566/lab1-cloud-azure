import os

import psycopg2
from flask import Flask, render_template_string

app = Flask(__name__)

PAGE = """<!doctype html>
<html lang="pl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Lab 1 — aplikacja w chmurze</title>
  <style>
    body { font: 16px system-ui, sans-serif; max-width: 760px; margin: 3rem auto; padding: 0 1rem; color: #172033; }
    h1 { color: #075985; }
    li { margin: .8rem 0; padding: .8rem; background: #f1f5f9; border-radius: .5rem; }
    small { color: #64748b; }
  </style>
</head>
<body>
  <h1>Aplikacja Lab 1 działa w Azure</h1>
  <p>Flask pobiera poniższe rekordy z PostgreSQL.</p>
  <ul>{% for row in rows %}<li><strong>{{ row[1] }}</strong><br>{{ row[2] }}<br><small>{{ row[3] }}</small></li>{% endfor %}</ul>
  <p><small>Model: IaaS · VM Linux · Nginx · Flask · PostgreSQL</small></p>
</body>
</html>"""


def connect_db():
    return psycopg2.connect(
        host=os.environ.get("DB_HOST", "127.0.0.1"),
        dbname=os.environ["DB_NAME"],
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASSWORD"],
        connect_timeout=3,
    )


@app.get("/")
def index():
    with connect_db() as connection, connection.cursor() as cursor:
        cursor.execute("SELECT id, title, details, created_at FROM lab_entries ORDER BY id")
        rows = cursor.fetchall()
    return render_template_string(PAGE, rows=rows)


@app.get("/health")
def health():
    with connect_db() as connection, connection.cursor() as cursor:
        cursor.execute("SELECT 1")
    return {"status": "ok", "database": "connected"}
