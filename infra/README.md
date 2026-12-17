# Self-hosted services

This compose file starts the API scaffold and Redis only. It does **not** start AI models, ComfyUI, Blender, Hunyuan3D, Wan or a GPU worker. Those require a separately prepared Linux/NVIDIA host, model weights and license review.

Start: `docker compose -f infra/docker-compose.yml up --build`

API: `http://localhost:8000/health`

Render submission intentionally returns HTTP 503 until a real queue/worker adapter is installed. Do not set `ZENO_WORKERS_CONFIGURED=true` as a workaround; the adapter check will still reject jobs.
