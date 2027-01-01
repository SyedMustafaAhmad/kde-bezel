# Booted user session: follower, login path, undo

Verified against: Plasma 6.8.4 (Arch, Frameworks 6.33, Qt 6.12.1, systemd 263 as PID 1) · Tested: 2027-01-01

Status: INTERIM. E1, E2, E3 done; E4 to E8 pending. Scripts and raw output: `lab/booted/` and `lab/booted/results/`.

## Verdicts (interim)

| id | question | answer | evidence |
|---|---|---|---|
| E1 | boot with systemd as PID 1, real login | works | `boot.sh start/login/logout`, `prepare-root.sh` |
| E2 | follower | works: 1 activation per apply by every route, extras in place 114 to 217 ms after Plasma's last write; no loops | `results/e2a.txt` |
| E2 | default start limit | BREAKS: more than 5 activations in 10 s put path and service units into "failed" and they stay dead; `StartLimitIntervalSec=0` on the service fixes it | `results/e2b-*.txt` |
| E2 | lost event | a change that lands in the last ms of a run is lost (path unit does not watch while its service runs, systemd path.c:557-558): 1 of 60 rounds | `results/e2b-no-limits.txt` |
| E2 | overlap | without a lock two parallel runs marked extras as "changed by the user" for good; with flock clean | `results/e2c.txt` |
| E3 | login path | follower runs once per login, nothing misfires, also without lingering; colour changes of an updated theme are picked up at login, changed defaults are not | `results/e3.txt`, `e3b.txt` |
| E4 | complete undo | clean on a heavily customised desktop and on a fresh profile, also with changes made while the theme was active and when undone while logged out; only leftover: an empty `breezerc` | `results/e4-custom.txt`, `e4b.txt`; prototype `baseline.sh` |
| E5 | remove one variant | other variant complete; schedule then falls to stock Breeze with an inconsistent LookAndFeelPackage; Dark Mode switch does nothing; the path unit can watch the look-and-feel directory (1 activation) | `results/e5.txt` |
| E6 | panels | values come back, text does not while plasmashell runs (it rewrites from memory, up to 10 s later); whole-layout restore with the shell stopped is byte-identical; plasmashell unit refuses more than 3 starts in 60 s | `results/e6.txt` |
| E6 | trap | during a login panels have no window yet and report height 0; recording that gave a 12 px panel after leaving | `results/e3c-*.txt` |
| E8 | install with automatic switching on | do not register the pair (it applies the theme at once); let the page do it; undo must not re-apply by hand but let the schedule choose; schedule survives | `results/e8.txt` |
