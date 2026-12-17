# Prompt format

The planner must return JSON, not free-form prose. Preserve the user's original language and normalize the structured fields.

Required project fields: title, logline, aspect_ratio, fps, duration_seconds, style, shots.

Each shot: id, title, duration_seconds, visual_description, camera (type, lens_mm, movement), lighting (time, key, fill), assets[], motion (type, intensity), video_prompt.

Rules:
- Shot durations must add up to the requested project duration within one frame of tolerance.
- Each shot needs a distinct visible action and an explicit camera movement or a deliberate locked camera.
- Keep character identity and named asset IDs stable across shots.
- For factual documentaries, put uncertain claims in notes; do not invent evidence or archive footage.
- Use one continuous take only when explicitly requested; otherwise storyboard shots may be separate.
- Generate preview first. Do not start final rendering without user approval.
