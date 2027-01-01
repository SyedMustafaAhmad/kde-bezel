# D. Visual rig: making Plasma 6.8 render headless, and what it looks like

Verified against: Plasma 6.8.4 (Frameworks 6.33, Qt 6.12) · Tested: 2027-01-01

Status: IN PROGRESS. Work folder: `research/lab/visual/`. Scratch copy of the rig: `/tmp/claude-0/s/451550809136/scratchpad/visual/lab/root.x86_64`.

## Verdicts

| id | question | answer | evidence |
|---|---|---|---|
| D1 | Can kwin_wayland --virtual composite on a kernel without DRM and udmabuf? | YES, route 1 (LD_PRELOAD shim `fake-udmabuf.c`) works, OpenGL ES via llvmpipe, blur included; Spectacle background screenshots take about 1 s. kwin_wayland's cap_sys_nice file capability must be removed first, or the preload is ignored | first.png |
