from typing import Optional
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="viralclipcut API", version="1.0.0")


class ClipRequest(BaseModel):
    source_url: str
    aspect_ratio: str = "9:16"
    resolution: str = "4K"
    language: str = "Marathi"
    app_id: Optional[str] = "com.dipaksurum.viralclipcut"


@app.get("/")
def health_check():
    return {
        "app": "viralclipcut",
        "app_id": "com.dipaksurum.viralclipcut",
        "status": "running",
    }


@app.post("/api/clip")
def create_clip_job(req: ClipRequest):
    return {
        "status": "queued",
        "app_id": req.app_id or "com.dipaksurum.viralclipcut",
        "source_url": req.source_url,
        "aspect_ratio": req.aspect_ratio,
        "resolution": req.resolution,
        "language": req.language,
    }
