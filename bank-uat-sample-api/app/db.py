# FUSION-UAT-TEAM-RULE: v1
# Owner: Fusion Advantec
# Classification: Internal
# PROJECT-RULE: banking-security v1
# @project bank-uat-sample-api
# @data-classification: Synthetic/Non-PII

"""Database helper. All database access must go through this module."""

import os

from psycopg import Connection, connect


def get_db_config() -> dict[str, str | int]:
    """Read database settings from environment variables supplied from a vault."""
    required = ("DB_HOST", "DB_NAME", "DB_USER", "DB_PASSWORD")
    missing = [name for name in required if not os.environ.get(name)]
    if missing:
        raise RuntimeError("Missing environment variables: " + ", ".join(missing))
    return {
        "host": os.environ["DB_HOST"],
        "port": int(os.environ.get("DB_PORT", "5432")),
        "dbname": os.environ["DB_NAME"],
        "user": os.environ["DB_USER"],
        "password": os.environ["DB_PASSWORD"],
    }


def get_connection() -> Connection:
    """Open a PostgreSQL connection. The caller must close it."""
    config = get_db_config()
    return connect(
        host=str(config["host"]),
        port=int(config["port"]),
        dbname=str(config["dbname"]),
        user=str(config["user"]),
        password=str(config["password"]),
        connect_timeout=5,
    )


def check_connection() -> bool:
    """Open a connection, run a simple probe query, and close it."""
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT 1")
            row = cur.fetchone()
        return row is not None and row[0] == 1
    finally:
        conn.close()


def account_exists(account_number: str) -> bool:
    """Return True if an accounts row exists for the given account_id."""
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute(
                "SELECT 1 FROM accounts WHERE account_id = %s",
                (account_number,),
            )
            return cur.fetchone() is not None
    finally:
        conn.close()
