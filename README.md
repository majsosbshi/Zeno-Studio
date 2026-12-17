# Zeno Studio

A mobile-first, Arabic RTL 3D scene editor and AI-directed production pipeline foundation.

## Open the app
- [Zeno Studio editor](https://majsosbshi.github.io/Zeno-Studio/)
- [AI Director](https://majsosbshi.github.io/Zeno-Studio/ai-studio.html)

## What works in the browser
- Three.js scene editor with object transforms, PBR material controls, camera controls and keyframes.
- GLB import/export and WebM capture where supported by the browser.
- AI Director page can generate a storyboard locally only when WebGPU and a compatible WebLLM model are available.
- AI Director exports a canonical `scene.json` and `timeline.json`.
- Project files preserve the scene/timeline documents, editor state and a manifest.

## Open-source stack
See [curated open-source tools and integration status](docs/OPEN_SOURCE_STACK.md).

## Production architecture
See [architecture](docs/architecture.md), [API contract](docs/api.md), [prompt format](docs/prompt-format.md), [Blender/FFmpeg pipeline](docs/BLENDER_PIPELINE.md), [ComfyUI integration notes](workflows/README.md), [model registry](model-registry/models.yaml), and [roadmap](docs/ROADMAP.md).

The API/worker architecture is scaffolded, not a hosted GPU service. The API refuses render jobs until real workers and a queue adapter are installed. GitHub Pages cannot run Hunyuan3D, Wan, ComfyUI or Blender inference. A separate GPU machine is required for those tasks.

## Local API scaffold
```bash
docker compose -f infra/docker-compose.yml up --build
```
The compose setup starts the API scaffold and Redis. It does not download model weights or launch GPU workers.

## License and model safety
Do not assume code licenses also cover model weights. Model entries are marked disabled pending review of exact weights, dependencies and commercial-use terms. See [model registry](model-registry/models.yaml).

## Project format
A `.zeno` export is JSON containing `scene`, `timeline`, `manifest` and `editor_state`. External GLB files must be kept alongside it; this version does not embed binary model files into the JSON export.
