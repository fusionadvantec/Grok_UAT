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
