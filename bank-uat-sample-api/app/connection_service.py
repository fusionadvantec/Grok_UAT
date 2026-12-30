# FUSION-UAT-TEAM-RULE: v1
# Owner: Fusion Advantec
# Classification: Internal
# PROJECT-RULE: banking-security v1
# @project bank-uat-sample-api
# @data-classification: Synthetic/Non-PII

"""Service layer for database connection checks and account lookups."""

import logging

from app import db

logger = logging.getLogger(__name__)


def _mask_account_number(account_number: str) -> str:
    """Mask an account number so only the last 4 characters are visible."""
    if len(account_number) <= 4:
        return "*" * len(account_number)
    return "*" * (len(account_number) - 4) + account_number[-4:]


def verify_db_connection() -> bool:
    """Connect to PostgreSQL via app.db and confirm the connection works."""
    ok = db.check_connection()
    if ok:
        logger.info("Database connection check succeeded")
    else:
        logger.error("Database connection check failed")
    return ok


def account_exists_by_number(account_number: str) -> bool:
    """Look up whether an account exists by account number (accounts.account_id)."""
    masked = _mask_account_number(account_number)
    exists = db.account_exists(account_number)
    logger.info(
        "Account existence check for %s: %s",
        masked,
        "found" if exists else "not found",
    )
    return exists
