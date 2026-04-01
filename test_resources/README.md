# MoshiMosh Test Resources

This directory keeps the API payloads used to validate the current MoshiMoshAI image and video pipeline.

## Default inputs

- `moshimosh_sdxl_runpod.json`
  - SDXL image-stage request.
  - Produces a still image / keyframe.
  - References `test_img.jpg` through `input.images`.

- `API_MoshiMoshAI(VideoGen)(v4)_runpod.json`
  - Current default Wan video-stage request.
  - Wrapped in the RunPod input format expected by `handler.py`.
  - Uses the current `RIFE VFI` node signature expected by the installed nodes.

## Customer source files

- `API_MoshiMoshAI(VideoGen)(v4).json`
  - Raw customer workflow export.
  - Not directly runnable through the worker until wrapped in `{"input": ...}` and aligned to current node signatures.

- `API_MoshiMoshAI(VideoGen) (2).json`
  - Older customer workflow kept for traceability.

## Legacy defaults

- `moshimosh_videogen_runpod.json`
  - Previous standardized Wan request.
  - Keep for regression comparison, not as the primary handoff default.

## Notes

- Files under `archive/` are historical references and are not the default test entrypoints.
- `input.images[].name` must match the filename referenced by `LoadImage` nodes in the workflow.
