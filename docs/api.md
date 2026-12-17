# Zeno API contract (MVP)

Base path: `/v1`. JSON over HTTPS. A production deployment must add authentication, rate limits, signed asset URLs and CORS allowlists before public exposure.

## Endpoints
- `GET /health` — service health and worker availability.
- `GET /v1/capabilities` — lists configured model/render adapters; unconfigured adapters are reported as unavailable.
- `POST /v1/projects` — create a project with a validated scene document.
- `GET /v1/projects/{project_id}` — retrieve project source.
- `POST /v1/jobs` — submit a preview/asset/final job. Returns HTTP 503 until a compatible worker is configured.
- `GET /v1/jobs/{job_id}` — retrieve job state.

## Job states
`queued → running → succeeded | failed | cancelled`. A worker must publish stage, progress, timestamps, output URIs and error details. Never synthesize progress on the client.

## Required job fields
`project_id`, `kind` (`planner|asset|video_preview|blender|media|final`), `quality` (`preview|draft|final`), `input_refs`, `seed`.

## Security
Do not expose ComfyUI or Blender worker ports publicly. Keep model endpoints behind the API gateway. Validate file type/size, scan uploads, use signed URLs and isolate each render job.
