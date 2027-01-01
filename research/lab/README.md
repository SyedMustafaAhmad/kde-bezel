# Bezel lab

Throwaway test rig and experiments behind `../10-lab-notes.md` (Plasma 6.8.4, Arch Linux packages, 2027-01-01).
Nothing here is part of the Bezel theme. Start with section 9 of the notes ("How to rebuild this rig") and the file index at its end.

- `rig/` builds and enters an Arch + Plasma chroot inside throwaway mount and PID namespaces, and starts headless sessions.
- `testpkgs/` holds small fixture packages with the id prefix `org.example.bezeltest` / `BezelTest`.
- `e1/` to `e6/` hold one experiment each (script plus `results/`).
- `screenshots/` holds two automated screenshots of System Settings pages.
