import sqlite3
from pathlib import Path

# Rutas relativas a la raíz del proyecto (funciona desde cualquier carpeta)
BASE_DIR = Path(__file__).resolve().parent.parent
DB_PATH = BASE_DIR / "data" / "radar.db"
SCHEMA_PATH = BASE_DIR / "sql" / "schema.sql"


def get_connection() -> sqlite3.Connection:
    """Abre una conexión a SQLite asegurando que las claves foráneas estén activas."""
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(DB_PATH)
    # En SQLite las Foreign Keys deben activarse en cada conexión nueva
    conn.execute("PRAGMA foreign_keys = ON;")
    return conn


def init_db() -> None:
    """Lee sql/schema.sql y crea las tablas e índices en data/radar.db."""
    schema_sql = SCHEMA_PATH.read_text(encoding="utf-8")

    with get_connection() as conn:
        conn.executescript(schema_sql)

    print(f"Base de datos inicializada correctamente en: {DB_PATH}")


def list_tables() -> list[str]:
    """Devuelve la lista de tablas creadas por el usuario en la base."""
    query = """
        SELECT name
        FROM sqlite_master
        WHERE type = 'table' AND name NOT LIKE 'sqlite_%'
        ORDER BY name;
    """
    with get_connection() as conn:
        cursor = conn.execute(query)
        return [row[0] for row in cursor.fetchall()]


if __name__ == "__main__":
    init_db()
    print("Tablas creadas:", list_tables())