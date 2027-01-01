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
