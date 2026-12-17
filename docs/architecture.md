# Zeno Studio — Architecture 0.1

## Product boundary
The Android/browser client is the control surface: prompt entry, project management, storyboard review, scene graph, touch editing, lightweight 3D preview, timeline and render queue. Heavy inference and final rendering belong on a separately operated GPU host. GitHub Pages serves only static client files; it is not a GPU inference server.

## Pipeline
Arabic/English prompt → constrained scene plan → reference images → GLB/PBR assets → camera and lighting → motion → preview → compositing → MP4 / GLB / editable Blender project.

## Services
- **API Gateway:** authentication boundary, projects, assets, jobs and render status.
- **Planner worker:** Qwen3/Qwen3-VL adapter; outputs validated `scene.json`.
- **Asset worker:** Hunyuan3D-2.1 or TRELLIS.2 adapter; outputs GLB and PBR maps.
- **Video worker:** ComfyUI workflows for Wan2.2 TI2V-5B, with optional I2V.
- **Blender worker:** converts scene data to .blend and frame sequences.
- **Media worker:** FFmpeg muxing, audio, subtitles and preview MP4.
- **Storage:** S3-compatible object storage, project metadata database, Redis queue and model/license registry.

## Canonical project package
```
project/
  scene.json
  timeline.json
  workflow.json
  scene.blend
  assets/*.glb
  renders/*.mp4
  manifest.json
```
The browser editor may export a portable JSON project while the server-side pipeline is not connected. Binary GLB assets remain separate files and must be included when packaging a full project.

## API contract
See [API](api.md). The API scaffold intentionally refuses render submission until a worker is configured. This avoids showing fake progress or pretending a model ran.

## Deployment modes
1. **Static/free client:** GitHub Pages; no inference service and no MP4 AI generation.
2. **Self-hosted:** run API, queue, ComfyUI, Blender and model workers on a Linux/NVIDIA machine you control.
3. **Temporary GPU host:** connect a user-controlled temporary host if available. Availability, quotas and persistence are not guaranteed.

## Model policy
Code license and weight license are tracked separately. A model is not enabled for commercial use until its exact weight license and dependencies are reviewed. See [model registry](../model-registry/models.yaml).

## Quality gates
- Scene and timeline JSON validate before queueing.
- Preview gate before final render; user approves a moving sample (default 10 seconds).
- Preserve project source and random seeds for reproducibility.
- Re-render only changed shots when dependency tracking allows it.
- Verify GLB textures/materials and check clip durations against timeline.
