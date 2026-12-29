# FUSION-UAT-TEAM-RULE: v1
# Owner: Fusion Advantec
# Classification: Internal
# PROJECT-RULE: banking-security v1
# @project bank-uat-sample-api
# @data-classification: Synthetic/Non-PII

from fastapi import FastAPI

app = FastAPI(title="bank-uat-sample-api")


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
