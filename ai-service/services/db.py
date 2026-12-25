"""PostgreSQL connection pool. The schema is created on first start."""
import os
from contextlib import contextmanager
from pathlib import Path

from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

DATABASE_URL = os.getenv(
    "DATABASE_URL", "postgresql://postgres:postgres@127.0.0.1:5433/projetmobile"
)

pool = ConnectionPool(
    DATABASE_URL, min_size=1, max_size=10, kwargs={"row_factory": dict_row}, open=True
)
pool.wait(timeout=10)  # fail at startup if the database is unreachable


@contextmanager
def db():
    """Yields a connection. Commits on success, rolls back on error."""
    with pool.connection() as conn:
        yield conn


with db() as c:
    # Stops several server workers from creating the schema at the same time.
    c.execute("SELECT pg_advisory_xact_lock(727001)")
    c.execute(Path(__file__).with_name("schema.sql").read_text(encoding="utf-8"))
