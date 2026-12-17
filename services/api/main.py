"""Zeno Studio API scaffold. Render jobs stay disabled until real workers are configured."""
from __future__ import annotations
import json, os, sqlite3, uuid
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Literal
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

DATA_DIR = Path(os.getenv("ZENO_DATA_DIR", "./data"))
DATA_DIR.mkdir(parents=True, exist_ok=True)
DB = DATA_DIR / "zeno.db"
app = FastAPI(title="Zeno Studio API", version="0.1.0")

def connect():
    db = sqlite3.connect(DB)
    db.row_factory = sqlite3.Row
    return db

def init_db():
    with connect() as db:
        db.execute("CREATE TABLE IF NOT EXISTS projects (id TEXT PRIMARY KEY, title TEXT NOT NULL, scene_json TEXT NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)")
        db.execute("CREATE TABLE IF NOT EXISTS jobs (id TEXT PRIMARY KEY, project_id TEXT NOT NULL, kind TEXT NOT NULL, quality TEXT NOT NULL, status TEXT NOT NULL, detail TEXT NOT NULL, created_at TEXT NOT NULL)")
init_db()

class ProjectCreate(BaseModel):
    title: str = Field(min_length=1, max_length=180)
    scene: dict[str, Any]

class JobCreate(BaseModel):
    project_id: str
    kind: Literal["planner","asset","video_preview","blender","media","final"]
    quality: Literal["preview","draft","final"] = "preview"
    input_refs: list[str] = Field(default_factory=list)
    seed: int | None = None

@app.get("/health")
def health():
    return {"ok": True, "service": "zeno-api", "workers_configured": os.getenv("ZENO_WORKERS_CONFIGURED") == "true"}

@app.get("/v1/capabilities")
def capabilities():
    ready = os.getenv("ZENO_WORKERS_CONFIGURED") == "true"
    return {"api": True, "planner": ready, "asset_generation": ready, "video_generation": ready, "blender_render": ready, "ffmpeg": ready, "note": "Workers must be installed and configured by the operator."}

@app.post("/v1/projects")
def create_project(payload: ProjectCreate):
    now = datetime.now(timezone.utc).isoformat()
    project_id = str(uuid.uuid4())
    with connect() as db:
        db.execute("INSERT INTO projects VALUES (?,?,?,?,?)", (project_id, payload.title, json.dumps(payload.scene, ensure_ascii=False), now, now))
    return {"project_id": project_id, "title": payload.title, "created_at": now}

@app.get("/v1/projects/{project_id}")
def get_project(project_id: str):
    with connect() as db:
        row = db.execute("SELECT * FROM projects WHERE id=?", (project_id,)).fetchone()
    if not row:
        raise HTTPException(404, "Project not found")
    return {"project_id": row["id"], "title": row["title"], "scene": json.loads(row["scene_json"]), "created_at": row["created_at"], "updated_at": row["updated_at"]}

@app.post("/v1/jobs")
def submit_job(payload: JobCreate):
    with connect() as db:
        exists = db.execute("SELECT id FROM projects WHERE id=?", (payload.project_id,)).fetchone()
    if not exists:
        raise HTTPException(404, "Project not found")
    if os.getenv("ZENO_WORKERS_CONFIGURED") != "true":
        raise HTTPException(503, detail={"code":"WORKERS_NOT_CONFIGURED","message":"No render worker is connected. No job was started."})
    # A real worker adapter must be installed before enabling this flag.
    raise HTTPException(503, detail={"code":"QUEUE_ADAPTER_MISSING","message":"Worker flag is not sufficient; install a queue adapter before accepting jobs."})

@app.get("/v1/jobs/{job_id}")
def get_job(job_id: str):
    with connect() as db:
        row = db.execute("SELECT * FROM jobs WHERE id=?", (job_id,)).fetchone()
    if not row:
        raise HTTPException(404, "Job not found")
    return dict(row)
