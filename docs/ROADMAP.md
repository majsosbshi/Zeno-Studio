# Zeno Studio roadmap

## Foundation and browser editor
- [x] Godot Android project structure and procedural ocean prototype
- [x] Three.js mobile browser editor and AI Director shell
- [x] Scene JSON v1 schema and timeline JSON v1 schema
- [x] Browser AI Director exports canonical scene/timeline documents
- [x] Editable project package stores scene, timeline, manifest and editor state
- [x] API contract and FastAPI project persistence scaffold
- [x] Docker Compose scaffold for API + Redis
- [x] Model registry separates code and weight license review
- [x] Blender scene builder creates editable .blend and preview frames from scene.json
- [x] FFmpeg script assembles H.264 MP4 from rendered frames
- [x] Curated open-source stack documented with license and integration boundaries
- [x] Imported GLB skeletal animation playback controls added
- [x] ComfyUI integration requirements documented; no unverified workflow is presented as working
- [x] Architecture, API and prompt-format documentation

## Next production milestones
- [ ] Add authenticated project/asset API and object storage
- [ ] Implement Redis-backed queue adapter and worker heartbeats
- [ ] Connect Qwen3-VL planner worker and validate every response against scene.schema.json
- [ ] Connect Hunyuan3D-2.1 asset worker and GLB/PBR validation
- [ ] Add ComfyUI service adapter and Wan2.2 TI2V-5B preview workflow
- [ ] Implement Blender headless worker: scene.json → .blend → frame sequence
- [ ] Implement FFmpeg media worker and WebSocket render status
- [ ] Add reference-image selection and persistent asset library
- [ ] Add 10-second moving preview approval gate before final rendering
- [ ] Add Android APK packaging and real-device performance tests

## Constraints
- Android/browser client is the control and preview surface; heavy inference runs on a separate GPU host.
- GitHub Pages is static hosting, not a model inference server.
- No paid API or subscription is required by the client. A GPU host is still needed for large models; a permanently free GPU host is not guaranteed.
- Do not mark a model adapter enabled until the exact code, weights, custom nodes and commercial terms have been reviewed.
