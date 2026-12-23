"""Skill vectors live in the `skills` table (pgvector). Each name is encoded once."""
import json

from services.db import db


def get_vector(model: str, name: str, encode) -> list:
    query = "SELECT embedding::text AS v FROM skills WHERE model=%s AND name=%s"
    with db() as c:
        row = c.execute(query, (model, name)).fetchone()
    if row is None:
        vector = encode(name)
        with db() as c:
            c.execute(
                "INSERT INTO skills (model, name, embedding) VALUES (%s, %s, %s::vector) "
                "ON CONFLICT (model, name) DO NOTHING",
                (model, name, json.dumps(vector)),
            )
            row = c.execute(query, (model, name)).fetchone()
    return json.loads(row["v"])
