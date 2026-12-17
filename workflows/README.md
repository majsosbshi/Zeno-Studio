# ComfyUI workflow integration

ComfyUI is intended to run as a separate service, not inside the static Android client. The production plan is to use:
- Wan2.2 TI2V-5B for a short moving preview.
- Image-to-video workflows when a reference image must preserve a subject's visual identity.
- Hunyuan3D-2.1 for image-to-3D assets.

No workflow is marked production-ready here because the exact ComfyUI version, model checkpoints, VAE files, custom nodes and GPU memory must match the host. Import the official workflow for the exact installed model, record its JSON export here, and store its model/node versions in the project manifest. Do not run a guessed node graph and call it a successful render.

The API scaffold currently has no ComfyUI adapter or job queue consumer; render submission remains disabled.
