# FUSION-UAT-TEAM-RULE: v1
# Owner: Fusion Advantec
# Classification: Internal
# PROJECT-RULE: banking-security v1
# @project bank-uat-sample-api
# @data-classification: Synthetic/Non-PII

from typing import Annotated

from fastapi import FastAPI, HTTPException, Path
from pydantic import BaseModel, Field

from app.connection_service import account_exists_by_number, verify_db_connection

app = FastAPI(title="bank-uat-sample-api")


class AccountNumberPath(BaseModel):
    """Validated path parameter for account lookup."""

    account_number: str = Field(..., min_length=1, max_length=20, pattern=r"^[0-9A-Za-z]+$")


class DbCheckResponse(BaseModel):
    connection_ok: bool
    account_exists: bool
    account_number: str


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/db-check/{account_number}", response_model=DbCheckResponse)
def db_check(
    account_number: Annotated[str, Path(min_length=1, max_length=20, pattern=r"^[0-9A-Za-z]+$")],
) -> DbCheckResponse:
    """Verify DB connectivity and whether the given account number exists."""
    # Re-validate through the Pydantic model so path input is model-checked (PR-4).
    params = AccountNumberPath(account_number=account_number)

    try:
        connection_ok = verify_db_connection()
    except Exception as exc:
        raise HTTPException(status_code=503, detail="Database connection failed") from exc

    if not connection_ok:
        raise HTTPException(status_code=503, detail="Database connection failed")

    try:
        exists = account_exists_by_number(params.account_number)
    except Exception as exc:
        raise HTTPException(status_code=503, detail="Account lookup failed") from exc

    return DbCheckResponse(
        connection_ok=True,
        account_exists=exists,
        account_number=params.account_number,
    )
