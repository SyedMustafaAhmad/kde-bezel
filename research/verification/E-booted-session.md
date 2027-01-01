# E. Booted user session: follower, login path, complete undo

Verified against: Plasma 6.8.4 (Arch Linux, Frameworks 6.33, Qt 6.12.1, systemd 263) · Tested: 2027-01-01

Status: E1 to E8 done. Scripts: `research/lab/booted/`, raw output: `research/lab/booted/results/`. All fixtures are throwaway test material (`org.example.booted.*`), not part of the theme. Statements are observed on the rig unless marked [source] or [inferred].

## Verdicts

| id | question | answer | evidence |
|---|---|---|---|
| E1 | Can the rig boot with systemd as PID 1 and log in the way a display manager does? | **Yes**, without systemd-nspawn, including logind session, `startplasma-wayland`, `systemd --user`, real logout and compositing | `boot.sh`, `prepare-root.sh` |
| E2a | Does a user path unit follow every route? | **Yes.** One activation per apply: command line, same theme again, `--keep-auto`, Dark Mode switch, day/night schedule, and the real System Settings module | `e2a.txt`, `final-units.txt` |
| E2b | Delay until the extras are in place | 114 to 401 ms after Plasma's last write (typically about 200 ms) | `e2a.txt` |
| E2c | Ten changes in quick succession | 10 real back-to-back applies collapse into 3 activations, fine. But **more than 5 activations within 10 s kill both units** ("start-limit-hit", "unit-start-limit-hit") and the follower stays dead until reset or next login. `StartLimitIntervalSec=0` on the service fixes it | `e2b-default-limits.txt`, `e2b-no-limits.txt` |
| E2d | Lost changes | **Yes, rarely:** a change in the last milliseconds of a run is not seen (3 of 110 provoked rounds). `OnSuccess=` a second look: 0 of 110 | `e2d.txt`; systemd v263 `src/core/path.c:557-558` [source] |
| E2e | Overlapping runs | Without a lock, parallel runs marked extras as "changed by the user" for good, so they were never applied again. With `flock`: clean | `e2c.txt` and section E2 |
| E2f | Loops | None: 0 activations in 15 idle seconds; the script never writes the watched file | `e2a.txt` |
| E2g | Environment of the service | Correct: `XDG_CONFIG_DIRS=~/.config/kdedefaults:/etc/xdg`, `WAYLAND_DISPLAY`, session bus | `e2a.txt`, section E2 |
| E2h | User changed or reset an extra in between | Survives both directions, but only if the ledger distinguishes "reset to default" from "never set" | `e2a.txt` part D |
| E3a | Logout and login with the theme active | Nothing changes (empty configuration diff); the follower runs once and does nothing; also without lingering | `e3.txt`, `e3b.txt` |
| E3b | Theme files updated while logged out | Colours are refreshed by the login; changed or added `defaults` keys are **not**; one apply with `--keep-auto` brings them | `e3.txt` part 2 |
| E3c | Login at "night" with the schedule on | Correct dark variant one second after login after a real sunset while logged out; the follower follows | `e8.txt` part D, `e3.txt` part 5 |
| E3d | Follower's first write during a login | **Broke the panel**: panels without a window report height 0; that was recorded and "restored" as a 12 px panel. Waiting for real values fixes it | `e3c-unguarded.txt`, `e3c-guarded.txt` |
| E4 | Is a complete undo possible? | **Yes.** Heavily customised, fresh, changed while in use, undone while logged out: only the installed files remained, plus an empty `breezerc` and at most one explicit panel thickness | `e4-custom.txt`, `e4b.txt` |
| E4b | Is re-applying the previous theme enough? | **No.** Icons, widget style, cursor, Plasma Style, splash, colour scheme and 61 colour keys stayed wrong | `e4-custom.txt` "undo A" |
| E5a | Removing one variant in System Settings | The other variant stays complete, wallpaper included (per-variant Plasma Styles work) | `e5.txt`, real module driven by `kcmdrive.cpp` |
| E5b | A Default key names a theme that is gone | Schedule: falls to stock **Breeze light**, `LookAndFeelPackage` keeps the dead id. Dark Mode switch: **does nothing** ("Unable to find the theme", exit 1). Login works | `e5.txt` |
| E5c | Can the path unit watch the look-and-feel directory? | Yes, a second `PathChanged=`; one activation per removal | `e5.txt` |
| E6a | Panel restyle and restore | Values return exactly. The text of `plasmashellrc` gains explicit keys; deleting those more than 10 s after the last change gives the original text back | `e6.txt` |
| E6b | Save and restore a whole layout | Byte-identical files and identical panels. Trap: `plasma-plasmashell.service` allows only 3 starts per 60 s, so call `reset-failed` first | `e6.txt` |
| E7a | `systemsettings kcm_lookandfeel` | Opens the Global Theme page; also switches an already open window to it | `screenshots/systemsettings-kcm_lookandfeel.jpg` |
| E7b | Notification with `busctl` alone | Arrives. A **button cannot be offered** that way: Plasma removes the actions as soon as the sender leaves the bus | `screenshots/notification-button-needs-live-sender.png` |
| E7c | What does the user see when the service fails? | Nothing. The path unit stays alive and the next theme change works. `OnFailure=` with a notification makes it visible | `screenshots/service-failure-notification.png` |
| E8 | Install while day/night switching is on | Do **not** register the pair: writing the currently showing half applies the theme at once. Let the user pick both on the page. Undo must let the schedule choose the theme | `e8.txt` |

The promise in the README holds on a real session, provided the corrections under "What this changes in the design" are made.

## E1. Booting with systemd as PID 1

`boot.sh` puts itself in its own cgroup, then `unshare --mount --pid --uts --ipc --cgroup --net --fork --kill-child`, mounts a fresh `cgroup2`, tmpfs on `run` and `tmp`, a minimal `/dev`, read-only `/sys` and `/proc/sys`, `pivot_root . .`, drops a few capabilities, and runs `env -i container=other /usr/lib/systemd/systemd`. `prepare-root.sh` enables lingering and gives KWin a virtual output.

```
$ boot.sh start          → booted: running (init pid 12609)        # 0 failed system units
$ boot.sh login          → logged in after about 1 s
$ loginctl               → c1 lab manager   /   c2 lab user
$ systemctl --user       → plasma-kwin_wayland, plasma-plasmashell, plasma-kded6, plasma-ksmserver … active; plasma-workspace-wayland.target active
$ qdbus6 org.kde.KWin /KWin supportInformation → Compositing is active / OpenGL ES / llvmpipe
```

Login is a transient system service with `PAMName=login` running `/usr/lib/plasma-dbus-run-session-if-needed /usr/bin/startplasma-wayland`, which is the `Exec` line of `plasma.desktop`. Logout is `org.kde.Shutdown.logout`, the call behind the Log Out button.

| Rig trap | Symptom | Fix (in the scripts) |
|---|---|---|
| PowerDevil waits for hardware services for up to 90 s | `plasma-workspace.target` never finishes; a logout in that state leaves `graphical-session.target` up and the next login fails ("Transaction … is destructive", startplasma exit 4) | unit masked; `login` waits for the target, `logout` for its end |
| KWin without compositing sends no frame callbacks | after a login plasmashell creates no panel windows, and panel properties are fallbacks | the visual rig's `fake-udmabuf.c` plus `setcap -r kwin_wayland` |
| Logout within about a second of the login | request lost, session stays | wait a few seconds |
| Screen locks after five idle minutes | screenshots show the lock screen | `kscreenlockerrc [Daemon] Autolock=false` |
| Two rigs at once | an early version looked up its init by process name; a copy of the script powered off the wrong rig and voided one run (repeated) | lookup by own cgroup, `BOOT_NAME` |

E2b, E2c and E3b were run before compositing was added; they test units and keys only. Everything else was run or repeated with it.

## E2. The follow mechanism

Prototype: `follow-sync.sh` (the sync step, built on `lab/v2/ledger.sh`), installed by `install-follow.sh`. Extras: `kdeglobals [KDE] AnimationDurationFactor`, `breezerc [Common] ShadowStrength`, `breezerc [Windeco] TitleAlignment`, height of every existing panel. Signals: `/KGlobalSettings notifyChange 3 0` and `/KWin reloadConfig`.

```
apply dark (already active)        activations=1  command=0.16s  package-written->extras-done=114 ms
apply light                        activations=1  command=0.22s                              167 ms
apply Breeze                       activations=1  command=0.15s                              194 ms
Dark Mode switch off / on          activations=1                                       256 / 141 ms
AutomaticLookAndFeel=true (day)    activations=1                                             195 ms
schedule -> night / -> day         activations=1                                       170 / 252 ms
slowest of 14                                                                                401 ms
```

**Start limit.** The defaults are 5 starts per 10 s for the service.

```
20 rewrites 0.3 s apart, defaults:                 activations=5   MISMATCH   path failed (unit-start-limit-hit), service failed (start-limit-hit)
20 rewrites 0.3 s apart, StartLimitIntervalSec=0:  activations=20  extras match
100 rewrites 0.02 s apart, StartLimitIntervalSec=0: activations=13  extras match
10 real plasma-apply-lookandfeel calls in 2.2 to 2.5 s: activations=3, both settings
```

A user who clicks through six themes in ten seconds would reach the limit [inferred]. The path unit's own trigger limit (200 per 2 s) was never reached.

**Lost changes.** While the service runs, systemd removes the watch, and when the run ends it does not compare contents. A loop inside the script ("read the id again at the end") narrows the gap but cannot close it. A second unit started by `OnSuccess=` reads the id after the watch is back:

```
plain path + oneshot:             wrong extras after 3 of 110 rounds      # second change 120 to 320 ms after the first
with OnSuccess=recheck service:   wrong extras after 0 of 110 rounds
```

**Overlap.** A oneshot unit cannot overlap itself, but a manual `bezel sync` can overlap the service. Four parallel runs without the lock ended with the right settings in all 15 rounds, but the log shows `shadow: changed by the user since, left alone` and `anim: changed by the user since, left alone`, although nobody had changed them. Both extras then stayed missing in all following sessions until the ledger was cleared by hand. The locked runs showed none of this.

**User changes.** Title alignment changed to `AlignRight` while the theme was active: kept through light, Breeze and dark. Animation speed reset to the default (System Settings deletes the key): kept through light and Breeze. The second case works only because an entry "written by us" whose key is now absent is treated as the user's decision.

**Units that passed** (`TUNED=1 RECHECK=1 install-follow.sh`; smoke test over apply, relogin and leaving in `final-units.txt`):

```ini
# NAME-follow.path
[Unit]
PartOf=graphical-session.target
StartLimitIntervalSec=0
[Path]
PathChanged=%E/kdedefaults/package
[Install]
WantedBy=plasma-workspace.target

# NAME-follow.service
[Unit]
After=plasma-plasmashell.service
PartOf=graphical-session.target
StartLimitIntervalSec=0
OnSuccess=NAME-recheck.service
OnFailure=NAME-failed.service
[Service]
Type=oneshot
TimeoutStartSec=60
ExecStart=%h/.local/share/NAME/sync
[Install]
WantedBy=plasma-workspace.target

# NAME-recheck.service: same ExecStart, StartLimitIntervalSec=0, no [Install], no OnSuccess
```

`WantedBy=plasma-workspace.target` keeps the follower out of other desktops and out of text logins, where `XDG_CONFIG_DIRS` lacks `kdedefaults`. A oneshot service has no start timeout by default, and the target waits for it, so a hung run could delay the login target: hence `TimeoutStartSec` and `busctl --timeout=10` [inferred, no hang was provoked].

## E3. The login path

`e3.sh`, `e3b.sh`, `e3c.sh`, `e8.sh` part D.

| Step | Result |
|---|---|
| Test dark active, log out, log in | no key differs; one run, no writes |
| Same without lingering, 14 s logged out (user manager really ended) | same; path unit active again |
| Accent changed and `BorderSize=Large` added to the theme while logged out | `DecorationFocus` 255,0,255 → 0,200,0 and a new `ColorSchemeHash` by itself; `BorderSize` missing until `plasma-apply-lookandfeel -a ID --keep-auto` |
| Breeze chosen, log in again | Breeze, extras gone. `BorderSize=Large` from the updated theme **stays** in `kdedefaults/kwinrc`, because Breeze does not name it |
| Theme changed, logout right after | extras were complete before the session ended; next login consistent |
| Real sunset while logged out | dark one second after login; the follower's login run already sees the dark id |
| Schedule **settings** edited while logged out (not a normal case) | startplasma uses the saved schedule, so light first; kded corrects it about 5 s later and the follower runs a second time |

**The panel trap.** For a moment after plasmashell appears on the bus, panels have no window; the scripting API then answers from the file, with 0 for a missing thickness. A panel of 30 px has no stored thickness (30 is the built-in start value):

```
unguarded:  panel 18: height 0 -> 60     after leaving the theme: 18 top 12 …      # was 30
guarded:    panel 18: height 30 -> 60    after leaving the theme: 18 top 30 …      # waits while any height is 0, here about 1 s
```

A related trap: `panel.opacity` reports `translucent` whenever the active Plasma Style lacks `[AdaptiveTransparency] enabled=true`, whatever is stored (plasma-workspace/shell/panelview.cpp:478-483). Record opacity from `plasmashellrc`, not from the live value.

## E4. Complete undo

Fixture (`customise.sh`): Breeze Dark as Global Theme, stub icon theme, Fusion, Breeze Light cursors, another Plasma Style, scheme BreezeClassic with two hand-edited colours, custom accent, own font, splash off, `ButtonsOnLeft`, `BorderSize`, own `breezerc` value, a second panel (30 px, auto-hide), a picture from the home directory on one activity and a plain colour on a second one. Control: one more logout and login without any theme changes nothing (0 differences).

| Case | Remaining differences after the undo | After one more login |
|---|---|---|
| customised, used through dark, light, dark and two logins | installed files; `[Panel 18][Defaults] thickness` absent → 30 | the same |
| fresh profile | installed files; empty `breezerc` | the same |
| cursor, font and a panel height changed by the user while the theme was active | exactly those three changes (and the GTK copies of them) | the same |
| another colour scheme chosen while the theme was active | that scheme, complete | the same |
| undone while logged out (no display, no plasmashell) | GTK files stale | installed files; the explicit thickness |

**What must be recorded**, from the user's own files only (layers below hidden), as present with value or absent:

| File | Group | Keys |
|---|---|---|
| kdeglobals | KDE | `LookAndFeelPackage`, `DefaultLightLookAndFeel`, `DefaultDarkLookAndFeel`, `widgetStyle`, `contrast`, `frameContrast` |
| kdeglobals | General | `ColorScheme`, `ColorSchemeHash` (plus the accent keys only if the tool ever changes them) |
| kdeglobals | Icons | `Theme` |
| kdeglobals | WM | `activeBackground`, `activeForeground`, `activeBlend`, `inactiveBackground`, `inactiveForeground`, `inactiveBlend` |
| kdeglobals | every `Colors:*` and `ColorEffects:*` group, including `Colors:Header][Inactive` | every key present |
| plasmarc | Theme | `name` |
| kcminputrc | Mouse | `cursorTheme` |
| ksplashrc | KSplash | `Theme`, `Engine` |
| kwinrc | org.kde.kdecoration2 | `library`, `theme`, `NoPlugin` |
| (not a key) | | id in `~/.config/kdedefaults/package`; which touched files did not exist |

That is 107 to 123 keys and takes about a second. Fonts, `BorderSize`, `ButtonsOnLeft/Right`, `TabBox`, `Placement` and wallpapers survived untouched because the theme's `defaults` do not name them; a theme that names one must record it. `AutomaticLookAndFeel` must not be recorded or restored: the tool never writes it.

**Undo order that gave these results** (`baseline.sh`):

1. Stop and disable the follower; otherwise the next step triggers it.
2. Revert the extras that still hold the written value. Without a running plasmashell, edit `plasmashellrc` directly.
3. Read the user's layer once more. Applying a theme had deleted widget style, icons, Plasma Style, cursor, splash and scheme from it, so anything there now was chosen later and wins over the baseline. If `ColorScheme` is present, keep all colour keys as they are.
4. Put the two Default keys back, each only if it still holds our id.
5. Schedule off: `plasma-apply-lookandfeel -a PREVIOUS --keep-auto`. Schedule on: do not apply; wait until kded has left our theme (see E8). Check that `kdedefaults/package` now holds the expected id, else stop.
6. Write back recorded keys and delete the others with `XDG_CONFIG_DIRS=/nonexistent`. Hiding the layers also matters for writing: a value equal to the theme default would otherwise not be written.
7. Signals: `notifyChange` 0, 2, 3, 5; `/KIconLoader iconChanged`; `/KWin reloadConfig`; and a hand-made `ConfigChanged` on `/kdeglobals` for `KDE`/`LookAndFeelPackage`. Without the last one, the GTK files stayed stale until the next login.
8. Delete the installed files last, and `breezerc` if it is empty and was not there before.

Steps 3 to 7 take about 2.5 s. `plasma-apply-lookandfeel` aborts (core dump) without a display; `QT_QPA_PLATFORM=offscreen` makes it work from a text login.

## E5. Removing one variant

`kcmdrive.cpp` loads the real `kcm_lookandfeel.so` and calls `removeRow(ID, true)`, which is what the "Delete Permanently" button does. The button is disabled for the active theme (`StaticLookAndFeel.qml:81`), so only the inactive variant can be removed.

```
default wallpaper (empty Image), asked from Plasma's image plug-in:
  Breeze: Next   light: BootedTest/contents/images/…   dark: BootedTest/contents/images_dark/…
after deleting the light variant:
  GONE  look-and-feel/org.example.booted.light, color-schemes/BootedTestLight.colors, desktoptheme/bootedtest-light
  dark variant, its style and the shared wallpaper present; dark still applies; default wallpaper still BootedTest
Dark Mode switch off:   nothing happens; plasma-apply-lookandfeel: "Unable to find the theme named …", exit 1
schedule, day:          package=org.kde.breeze.desktop, LookAndFeelPackage=org.example.booted.light (dead id), extras reverted by the follower
schedule, night:        org.example.booted.dark, extras back
login in that state:    works, Breeze
```

With `PathChanged=%h/.local/share/plasma/look-and-feel` added, the removal caused one activation. It will also fire when any other theme is installed or removed [inferred], which is harmless for an idempotent script.

Limit of this result: the visual rig showed that a wallpaper named only in `plasmarc` is not picked up by a running plasmashell (`D-visual-rig.md`, D5). The booted rig agrees: after a live apply the desktop still showed Plasma's picture, after the next login the test wallpaper (`screenshots/after-login-wallpaper-from-plasma-style.jpg`).

## E6. Panels

`e6.sh`, through `busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s '…'`. The reply is one quoted line (`s "…\n…"`) that has to be unescaped.

| Check | Result |
|---|---|
| height, floating, opacity, lengthMode set on two panels | live at once; written to `plasmashellrc` up to 10 s later (`shellcorona.cpp:84`) |
| values restored through the API | all properties as before |
| text of `plasmashellrc` | extra lines `panelLengthMode=0`, `panelOpacity=0`, and a thickness that was absent |
| absent keys deleted with `kwriteconfig6`, lower layers hidden, 14 s after the change | identical to the original; still identical after plasmashell wrote again and after its restart |
| the same too early (3 s after the change) | plasmashell wrote its in-memory values back (seen in an earlier run) |
| plain restart of plasmashell | files identical |
| layout saved with the shell stopped, replaced by another one, copied back with the shell stopped | both files byte-identical, also after the shell has settled and stopped again; same panels, wallpaper plug-in back |
| more than 3 starts of `plasma-plasmashell.service` in 60 s | "start of the service was attempted too often", **no shell**; `systemctl --user reset-failed plasma-plasmashell.service` before each start avoids it |

Panel extras need a different ownership rule: a stock panel already has explicit lines (`floating=1`, `thickness=46`), so "the user's file has no value" does not mean "the user has not set it". Compare with Plasma's default, or ask.

## E7. Small usability checks

- `systemsettings kcm_lookandfeel` opens Global Theme. With System Settings open on Colors, the same command switched the existing window and returned with exit 0.
- `busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications Notify 'susssasa{sv}i' NAME 0 ICON TITLE TEXT 0 0 15000` shows a normal popup.
- A button needs a sender that stays connected: Plasma clears the actions when the sender's bus name disappears (`libnotificationmanager/abstractnotificationsmodel.cpp:62-75`), and `busctl` exits at once. `notify-send -A open="…"` shows the button because it waits, but libnotify is an extra package. Not worth it: open the page directly.
- A failing sync (exit 3): theme applied, no extras, no message; `systemctl --user --failed` lists it. The next theme change ran normally.

## E8. Installing while the schedule is on

```
files copied, baseline recorded, follower on, pair not registered:   nothing changes
DefaultDarkLookAndFeel written (it is day):                           nothing changes
DefaultLightLookAndFeel written:                                      the test theme is applied immediately
pair picked in the two boxes of the page, Apply (real module):        light by day, dark by night, extras follow, AutomaticLookAndFeel stays true
undo at night, installed by day:                                      Breeze Dark at once, Breeze light next morning; only an empty breezerc left
```

Undo with the schedule on: once the Default keys are back, kded applies the right half of the old pair by itself. Applying the recorded theme by hand would show the wrong half until the next transition, and the recorded colours and `LookAndFeelPackage` may belong to the other half. So restore colours and id only if the theme now active equals the recorded one.

## What this changes in the design

1. **Unit settings are part of the design:** `StartLimitIntervalSec=0`, a second look through `OnSuccess=`, `TimeoutStartSec=60`, `OnFailure=` with a notification, `WantedBy=plasma-workspace.target` for both path and service. With systemd's defaults the follower can die during ordinary browsing of themes.
2. **The sync step must hold a lock** and must use the same lock as `bezel sync`, install and uninstall.
3. **The ledger needs three states:** written by Bezel (with value), owned by the user, untouched. Written but now absent means "the user reset it". There must be a way to hand a setting back to Bezel, since "owned by the user" is permanent.
4. **Panels:** wait for real values after a login, read opacity from the file, record absent keys as absent and delete them again at least 10 s after the last change or with the shell stopped. Decide ownership by comparison with Plasma's defaults.
5. **Undo is a procedure, not a re-apply:** record the table in E4, follow its eight steps, and let later choices of the user win. This replaces "switch back to the previous Global Theme" in the plan.
6. **Install step 1 depends on `AutomaticLookAndFeel`.** Off: register the pair, nothing visible happens. On: do not register; open the page and tell the user to pick Bezel Light and Bezel Dark in the two boxes. Registering silently would break "changes nothing visible".
7. **Removal of one variant:** watch the look-and-feel directory as well. If a Default key names a Bezel theme that is gone, restore that key from the baseline, or reinstall the missing part. Otherwise the Dark Mode switch is dead and the schedule leaves Bezel for Breeze.
8. **Updates:** a login refreshes colours only. The updater must apply once with `--keep-auto` if a Bezel theme is active, and must delete keys that only Bezel named from `kdedefaults`, because they survive a change to Breeze.
9. Design point 3 stands for the Plasma Styles. For the wallpaper, combine it with the result of D5 (one wallpaper package per variant named in the Global Theme), since `plasmarc` alone does not work live.

## How to rebuild this rig

```sh
export LAB=/var/tmp/bezel-lab; cd research/lab
sudo -E rig/00-build-rig.sh                                     # Arch rig, see 10-lab-notes.md section 9
export BOOT_WORK=/var/tmp/bezel-booted BOOT_ROOT=/var/tmp/bezel-booted/root; mkdir -p $BOOT_WORK/share
sudo cp -a -x $LAB/root.x86_64 $BOOT_ROOT
sudo env RIG_ROOT=$BOOT_ROOT LAB=$LAB rig/rig.sh --root pacman -S --needed --noconfirm gcc pkgconf
sudo booted/prepare-root.sh $BOOT_ROOT
sudo -E booted/boot.sh start; sudo -E booted/boot.sh root /repo/booted/build-kcmdrive.sh
sudo -E booted/boot.sh newhome; sudo -E booted/boot.sh login; sleep 8
sudo -E booted/boot.sh user env TUNED=1 RECHECK=1 /repo/booted/install-follow.sh
sudo -E booted/boot.sh user /repo/booted/e2a.sh                 # inside scripts: e2a to e2d, e5, e6, e7 (e6 and e7 need $BOOT_WORK/share/e6 and /e7, mode 777)
sudo -E booted/e4b.sh                                           # host scripts: e3, e3b, e3c, e4 (custom|fresh), e4b, e8
sudo -E booted/boot.sh stop
```

The host scripts also need `BOOT_SHARE=$BOOT_WORK/share`. Needs root, a cgroup2 mount on the host, `unshare`, `nsenter`, python3. The list was assembled from the commands used here and not run as one script. `boot.sh` deletes nothing: old profiles stay as `/home/lab-old-*` in the root, and empty cgroup directories remain until `rmdir` or a reboot.

## Still open

- Plasma 6.6: none of this was repeated there. `OnSuccess=` needs systemd 249 or newer [from memory].
- Other distributions: whether `systemctl --user enable` is allowed or preset differently, and sessions started without the systemd boot of Plasma (`startkderc [General] systemdBoot=false`), where `plasma-workspace.target` does not exist.
- More than one screen: the fixture used two activities, not two monitors.
- The repair of a dead Default key was designed here, not built; only its trigger was tested.
- `kde-gtk-config` briefly writes `AnimationDurationFactor` in memory while drawing title bar buttons (`kded/kwin_bridge/dummydecorationbridge.cpp:146-170`). No leak into the user's file was seen in any run, but it is a place to look if the key ever reappears.
- Running applications were not checked one by one for taking over restored colours without a restart.
