# Blender and FFmpeg local pipeline

The Blender builder turns a valid `scene.json` into an editable `scene.blend` and PNG frame sequence. It imports a GLB when an asset has a valid `asset_uri`. If no GLB exists, it creates a clearly labeled proxy sphere carrying the original asset prompt. A proxy is not a generated model and must be replaced before a final-quality delivery.

## Preview (first 10 seconds, 540×960)
```bash
blender -b --python blender/build_scene.py -- --scene examples/scene.example.json --output renders/preview --quality preview
bash scripts/render_mp4.sh renders/preview/frames renders/preview/preview.mp4 24
```

## Draft (720×1280)
```bash
blender -b --python blender/build_scene.py -- --scene scene.json --output renders/draft --quality draft
bash scripts/render_mp4.sh renders/draft/frames renders/draft/draft.mp4 24
```

## Final (1080×1920)
Only after reviewing the moving preview:
```bash
blender -b --python blender/build_scene.py -- --scene scene.json --output renders/final --quality final --approved-preview
bash scripts/render_mp4.sh renders/final/frames renders/final/final.mp4 24
```

Render speed depends on Blender build and hardware. This script uses EEVEE and CPU-compatible settings; it does not invoke Wan, Hunyuan3D or an AI video model.
