# Zeno Studio — Open-source production stack

This document records the open-source components selected for Zeno Studio. The goal is to reuse mature projects instead of copying entire applications or adding unmaintained dependencies.

## Browser editor and 3D runtime

| Component | Upstream | License / notes | Zeno role |
|---|---|---|---|
| Three.js | https://github.com/mrdoob/three.js | MIT | Existing real-time 3D viewport, GLTF import/export, controls and materials |
| Threepipe | https://github.com/repalash/threepipe | Apache-2.0 | Candidate for optional advanced rendering/post-processing and editor plugins; not yet bundled |
| MyMotionStudio | https://github.com/rodolphe37/my-motion-studio | MIT | Reference implementation for offline-first 2D/3D timeline, scene composition and export UX |
| Ekza Studio | https://github.com/ekza-space/ekza-studio | Verify repository license before reuse | Reference for rigging, IK, dope sheet, graph editor and VRM/GLB animation authoring |

## AI generation (separate GPU host)

| Component | Upstream | License / notes | Zeno role |
|---|---|---|---|
| ComfyUI | https://github.com/comfyanonymous/ComfyUI | GPL-3.0; review custom-node and model licenses separately | Workflow runtime and API for image/video/3D pipelines |
| Wan2.2 | https://github.com/Wan-Video/Wan2.2 | Apache-2.0 code; verify exact model-weight terms | Optional text/image-to-video worker |
| Hunyuan3D | https://github.com/Tencent-Hunyuan/Hunyuan3D-2 | Review model and weight license before enabling | Optional 3D asset generation worker |
| Qwen | https://github.com/QwenLM | Review each model's license and size | Optional planner/vision worker |

No AI model is downloaded to or run by GitHub Pages. Large models require a compatible GPU host; this repository does not promise free or always-on GPU capacity.

## Rendering and media

| Component | Upstream | License / notes | Zeno role |
|---|---|---|---|
| Blender | https://github.com/blender/blender | GPL-3.0-or-later | Editable scene construction, animation and frame rendering |
| FFmpeg | https://github.com/FFmpeg/FFmpeg | LGPL/GPL depending on build configuration | MP4 encoding, audio muxing and media inspection |
| glTF Transform | https://github.com/donmccurdy/glTF-Transform | MIT | Candidate asset optimization, validation and texture processing |

## Integration rules

1. Prefer libraries and documented APIs over embedding another complete studio.
2. Pin exact versions/commits before shipping; do not use floating latest dependencies in production.
3. Track source-code license, model-weight license, custom-node license and output restrictions separately.
4. Keep the Android browser client lightweight. Run Blender, ComfyUI and large model inference only on a separately configured host.
5. Clearly label proxy geometry and placeholder outputs. Never label them as AI-generated assets.
6. Run automated syntax, schema, API and export tests before deployment.

## Current integration status

- Three.js: integrated in the browser editor.
- GLTFLoader: integrated for GLB/glTF import.
- GLTFExporter: integrated for GLB export.
- Imported GLB skeletal animation: playback controls added in the editor; device testing remains required.
- Blender and FFmpeg: scripts exist, but are not hosted as a production worker.
- ComfyUI/Wan/Hunyuan/Qwen: documented integration targets, not yet connected to a running inference service.
- Threepipe, MyMotionStudio, Ekza: evaluated as references/candidates; not bundled.

## Why not install every GitHub project?

GitHub contains incompatible engines, duplicate editors, experimental models, and projects with different licenses and hardware requirements. Installing all of them would make the mobile app slower and less reliable. Zeno uses a curated, replaceable stack with explicit compatibility and license checks.
