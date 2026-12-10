import os
import sqlite3
from pathlib import Path

from flask import Flask, render_template_string

app = Flask(__name__)

PAGE = """<!doctype html>
<html lang="pl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Lab 1 — aplikacja PaaS</title>
  <style>
    body { font: 16px system-ui, sans-serif; max-width: 760px; margin: 3rem auto; padding: 0 1rem; color: #172033; }
    h1 { color: #075985; }
    li { margin: .8rem 0; padding: .8rem; background: #f1f5f9; border-radius: .5rem; }
    small { color: #64748b; }
  </style>
</head>
<body>
  <h1>Aplikacja Lab 1 działa w Azure App Service</h1>
  <p>Flask pobiera poniższe rekordy z bazy SQLite dołączonej do pakietu aplikacji.</p>
  <ul>{% for row in rows %}<li><strong>{{ row[1] }}</strong><br>{{ row[2] }}<br><small>{{ row[3] }}</small></li>{% endfor %}</ul>
  <p><small>Model: PaaS · Azure App Service · Flask · SQLite</small></p>
</body>
</html>"""


def read_entries():
    db_path = Path(os.environ.get("LAB1_DB_PATH", Path(__file__).with_name("lab1.db")))
    uri = f"file:{db_path.resolve()}?mode=ro"
    with sqlite3.connect(uri, uri=True) as connection:
        return connection.execute(
            "SELECT id, title, details, created_at FROM lab_entries ORDER BY id"
        ).fetchall()


@app.get("/")
def index():
    return render_template_string(PAGE, rows=read_entries())


@app.get("/health")
def health():
    read_entries()
    return {"status": "ok", "database": "connected"}
