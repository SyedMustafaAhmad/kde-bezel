<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo-light.svg" width="96" alt="">
  </picture>
</p>
<h1 align="center">Bezel</h1>
<p align="center">A KDE Plasma theme designed for Framework computers.<br>Graphite or silver, and one coloured bezel you can swap.</p>
<p align="center"><a href="https://syedmustafaahmad.github.io/kde-bezel/">See it on the website</a> · <a href="https://github.com/SyedMustafaAhmad/kde-bezel/releases/latest">Download as a zip</a></p>

## Install

1. Open a terminal, paste this, press Enter. It asks nothing and needs no password.

   ```bash
   curl -fsSL https://raw.githubusercontent.com/SyedMustafaAhmad/kde-bezel/main/install.sh | sh
   ```

2. System Settings opens on **Global Theme**. Click **Bezel Dark** or **Bezel Light**, leave the
   boxes as they are, then **Apply**. (Night schedule on? Choose Bezel in both the Light and the Dark box.)

That is all. Colours, panel look, wallpaper, splash screen, terminal, editor and animation speed follow your choice.
To undo everything: `~/.local/bin/bezel uninstall`

Prefer a download? Get the zip from the [latest release](https://github.com/SyedMustafaAhmad/kde-bezel/releases/latest),
unpack it, open a terminal in that folder and run `sh install.sh`.

Needs KDE Plasma 6.6 or newer. No curl? Use `wget -qO- URL | sh` with the same address.

![Bezel Dark](docs/img/dark.webp)
![Bezel Light](docs/img/light.webp)

## What you get

| Part | What Bezel does |
|---|---|
| **Colours** | A dark and a light scheme in seven colours each, for apps, title bars, tinted folders and GTK apps. Text contrast is checked in all 14 |
| **Panel and popups** | Redrawn: framed panel, launcher, calendar, notifications and tooltips, task buttons with a coloured bar, list highlights, popup headers |
| **Wallpaper** | Original vector drawing in dark and light, composed for eight screen shapes. Also on the lock screen |
| **Splash screen** | Its own animated start-up screen, dark and light |
| **Terminal and editor** | Matching Konsole colours and profiles, and Kate themes, that switch with dark and light |
| **Launcher button** | The Bezel mark |
| **Behaviour** | Animations 25 % shorter, a clearer close button, and Plasma's dark mode switch and night schedule move between the two variants |
| **Panel layout** | Optional: a floating bar with centred apps, which keeps your pinned ones |
| **One command** | Swaps the colour everywhere at once, and puts your old look back when you uninstall |

**Not included:** fonts, an icon pack, a cursor, or new shapes for buttons and windows. Those stay Plasma's own (Breeze),
which keeps Bezel sharp at Framework's display scales and working after Plasma updates.

## Swap the bezel

```bash
bezel accent lavender
```

Orange, lavender, sage, pink, gray, green, red. Wallpaper, folders, selection, launcher and splash all change together.

![The seven bezel colours](docs/img/accents.webp)

## Use the Bezel panel

Your own panels stay as they are. If you want the one in the pictures:

```bash
bezel layout on
```

`bezel layout off` brings your panels back exactly as they were. Avoid the "Desktop and window layout" box in System
Settings: Plasma then deletes your panels without a copy.

## How far it reaches

| | |
|---|---|
| Follows Bezel fully | KDE and Qt apps, the Plasma desktop, Konsole, Kate, GTK 3 and 4 apps |
| Follows dark/light and accent only | libadwaita (GNOME) apps, Flatpak GTK apps |
| Not touched | display scale, shortcuts, touchpad, power settings, login screen, boot logo |

**Your own choices win.** If you picked your own wallpaper, accent colour, launcher icon, Konsole profile or animation
speed, Bezel leaves it alone and tells you. `bezel full` replaces wallpaper, launcher icon and accent as well.

**Dark mode.** Plasma's dark mode switch and "Switch to Dark Mode at Night" go between Bezel Light and Bezel Dark.

**Any screen.** The wallpaper is a vector drawing composed separately for 3:2, 16:10, 16:9, 4:3, 21:9, 32:9 and portrait,
so it is sharp at any resolution. Sizes come from your font and screen, not from fixed pixels.

![Ultrawide](docs/img/ultrawide.webp)

## Commands

| | |
|---|---|
| `bezel dark`, `bezel light` | switch variant |
| `bezel accent COLOUR` | swap the bezel |
| `bezel layout on`, `off` | Bezel's panel, or yours |
| `bezel status`, `bezel doctor` | what is active, what was changed, what is wrong |
| `bezel update` | newest version |
| `bezel uninstall` | put everything back and remove Bezel |

If the terminal says `bezel: command not found`, use `~/.local/bin/bezel` or log out and in once.

<details>
<summary><b>Read the script first, or install from a clone</b></summary>

```bash
git clone https://github.com/SyedMustafaAhmad/kde-bezel
```

```bash
cd kde-bezel && ./install.sh
```

Add `--dark` or `--light` to switch right away, `--accent=sage` to start with another colour.
</details>

<details>
<summary><b>What the installer does to your system</b></summary>

- Copies files to `~/.local/share` and one command to `~/.local/bin`. Nothing outside your home directory, no root.
- Points Plasma's light/dark pair at Bezel.
- Adds a small systemd user unit that notices when you pick a theme, so the parts a theme cannot carry (animation speed,
  Konsole profile, running wallpaper) follow. Turn it off with `bezel follow off`.
- Records every setting it writes, with the previous value. Picking another theme reverts them; uninstalling also
  restores the icons, colours, cursor and style you had before.
</details>

<details>
<summary><b>Framework hardware notes</b></summary>

- **Laptop 16:** colours look too strong until you set System Settings > Display > Color profile to "Built-in".
- **Laptop 12:** in tablet mode Plasma enlarges its controls by itself; Bezel keeps the standard panel height for touch.
- **Login screen:** it keeps its standard look. It runs before you log in and cannot read a theme from your home folder.
</details>

## Status

Version 0.9.1, an early public version. The full install, switch and uninstall cycle is tested automatically on
Plasma 6.6.7 and 6.8.4. It has been checked in rendered sessions, not yet on every Framework model:
[reports are welcome](https://github.com/SyedMustafaAhmad/kde-bezel/issues), ideally with the output of `bezel doctor`.

## Rebuild or adapt it

Every colour and size comes from [`src/tokens.json`](src/tokens.json). See [CLAUDE.md](CLAUDE.md) for how the theme is
put together and how to bring it to a new Plasma version, [CONTRIBUTING.md](CONTRIBUTING.md) to change it, and
[`research/`](research/) for why it is the way it is.

---

Bezel is an unofficial community project. It is not affiliated with or endorsed by Framework Computer Inc. or KDE.
"Framework" is a trademark of its owner. Code and theme files: GPL-3.0-or-later. Wallpaper and mark: CC-BY-SA-4.0.
