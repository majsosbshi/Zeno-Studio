# Zeno Studio — Mobile Editor Shell

This milestone replaces the prototype's floating playback panel with a mobile-first editor layout.

## Included
- Embedded live 3D scene viewport using a Godot SubViewport.
- Top project header and compact scene tool row.
- Add Object creates a visible primitive in the active 3D world.
- Camera cycles through cinematic, wide and telephoto field-of-view presets.
- Inspector and Asset Library drawers open over the viewport and can be closed.
- Timeline slider seeks through the ten-second camera animation; playback, pause, restart and end controls are wired.
- Compatibility renderer remains selected for Android-oriented testing.

## Current limitations
- The inspector currently displays scene information; editable transform/material fields are a later milestone.
- Save currently reports a session save point only; project serialization is not implemented yet.
- Asset Library is a scene inventory placeholder, not an importer/browser yet.
- No Android runtime test or render/export validation is claimed by this commit.
