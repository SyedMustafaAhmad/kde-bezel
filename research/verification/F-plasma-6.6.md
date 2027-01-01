# Plasma 6.6 check: does the design hold on the minimum version?

Verified against: Plasma 6.6 on Ubuntu 26.04 "resolute" packages (exact versions: section F1) · Tested: 2027-01-01

Status: IN PROGRESS (rig being built). Rig: `/tmp/claude-0/s/451550809136/scratchpad/lab66/`. Scripts: `research/lab/plasma66/`.

## Verdicts

| id | question | answer | evidence |
|---|---|---|---|
| F1a | Does a Plasma 6.6 session run in a chroot here? | Yes: Plasma 6.6.7, KWin 6.6.7, Frameworks 6.24.0, Qt 6.10.2 from resolute + resolute-updates | F1 |
| F1b | Does KWin 6.6 composite without GPU and udmabuf? | **Yes, with QPainter** (6.8 cannot). Run inside Xvfb it gives real full-desktop screenshots | F1, `lab/plasma66/shots/` |

(working notes) KWin ScreenShot2 needs OpenGL (answers "cancelled" under QPainter) -> capture Xvfb -fbdir instead.
