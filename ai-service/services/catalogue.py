"""
Training catalogue stored in the `formations` table.
Entries from the code are added once; after that the database wins,
so you can edit the rows in SQL (restart the server to reload).
"""
from psycopg.types.json import Jsonb

from services import recommendation_service
from services.db import db


def sync_catalogue() -> None:
    catalogue = recommendation_service.CATALOGUE_FORMATIONS
    with db() as c:
        c.execute("SELECT pg_advisory_xact_lock(727002)")
        known = {r["competence"] for r in c.execute("SELECT DISTINCT competence FROM formations")}
        for name, actions in catalogue.items():
            if name not in known:
                for position, action in enumerate(actions):
                    c.execute("INSERT INTO formations VALUES (%s, %s, %s)",
                              (name, position, Jsonb(action)))
        rows = c.execute("SELECT competence, action FROM formations ORDER BY competence, position").fetchall()
    loaded: dict = {}
    for row in rows:
        loaded.setdefault(row["competence"], []).append(row["action"])
    catalogue.clear()
    catalogue.update(loaded)
