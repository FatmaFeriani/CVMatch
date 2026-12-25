import os

from fastapi import Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware

from routers import app_data, auth, extraction, matching
from services.catalogue import sync_catalogue

app = FastAPI(title="BridgeRH AI Service", version="2.0")
sync_catalogue()

cors_origins = [
    origin.strip()
    for origin in os.getenv(
        "CORS_ORIGINS",
        "http://localhost:5000,http://127.0.0.1:5000",
    ).split(",")
    if origin.strip()
]
app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origins,
    allow_methods=["*"],
    allow_headers=["*"],
)

signed_in = [Depends(auth.current_user)]
app.include_router(auth.router, prefix="/auth", tags=["Auth"])
app.include_router(extraction.router, prefix="/extract", tags=["Extraction NLP"], dependencies=signed_in)
app.include_router(matching.router, prefix="/match", tags=["Matching"], dependencies=signed_in)
app.include_router(app_data.router, prefix="/api", tags=["Mobile app"])


@app.get("/health")
def health():
    return {"status": "ok", "version": "2.0", "mode": "NLP hybride"}
