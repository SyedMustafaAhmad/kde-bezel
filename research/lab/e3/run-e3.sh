#!/bin/bash
# E3 inner script: runs inside the headless session (see rig/session.sh).  usage: run-e3.sh TAG full|geometry
set -u
TAG=$1; MODE=${2:-full}
OUT=/lab/e3/$TAG; rm -rf "$OUT"; mkdir -p "$OUT"
ID=org.example.bezeltest.dark
js() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1" 2>&1; }
snap() { cp -a "$XDG_CONFIG_HOME" "$OUT/$1.config"; }
PANELS_JS='var ps = panels(); var out = []; for (var i = 0; i < ps.length; i++) { var p = ps[i]; out.push("panel id=" + p.id + " screen=" + p.screen + " location=" + p.location + " formFactor=" + p.formFactor + " height=" + p.height + " floating=" + p.floating + " lengthMode=" + p.lengthMode + " alignment=" + p.alignment + " offset=" + p.offset + " length=" + p.length + " min=" + p.minimumLength + " max=" + p.maximumLength + " hiding=" + p.hiding + " opacity=" + p.opacity + " widgets=[" + p.widgets().map(function (w) { return w.type; }).join(",") + "]"); } var g = screenGeometry(0); out.push("screenGeometry(0)=" + g.width + "x" + g.height + " screenCount=" + screenCount + " gridUnit=" + gridUnit); var ds = desktops(); for (var j = 0; j < ds.length; j++) { var d = ds[j]; d.currentConfigGroup = ["Wallpaper", d.wallpaperPlugin, "General"]; out.push("desktop id=" + d.id + " screen=" + d.screen + " plugin=" + d.type + " wallpaperPlugin=" + d.wallpaperPlugin + " Image=" + d.readConfig("Image") + " FillMode=" + d.readConfig("FillMode")); } print(out.join("\n"));'
wait_panels() { for i in $(seq 1 60); do [ "$(js 'print(panels().length)')" = "$1" ] && return 0; sleep 0.5; done; echo "timeout waiting for $1 panels" >&2; }
wait_min_panels() { for i in $(seq 1 60); do n=$(js 'print(panels().length)'); [ "${n:-0}" -ge 1 ] 2>/dev/null && return 0; sleep 0.5; done; }

wait_min_panels; sleep 3
snap 00-default; js "$PANELS_JS" > "$OUT/00-panels.txt"
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.dumpCurrentLayoutJS > "$OUT/00-dump.js" 2>&1

if [ "$MODE" = full ]; then
  plasma-apply-lookandfeel -a "$ID" > "$OUT/01-apply.log" 2>&1; echo "[exit $?]" >> "$OUT/01-apply.log"; sleep 6
  snap 01-applied; js "$PANELS_JS" > "$OUT/01-panels.txt"
fi

plasma-apply-lookandfeel -a "$ID" --resetLayout > "$OUT/02-apply-reset.log" 2>&1; echo "[exit $?]" >> "$OUT/02-apply-reset.log"
sleep 2; wait_panels 2; sleep 6
snap 02-applied-reset; js "$PANELS_JS" > "$OUT/02-panels.txt"
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.dumpCurrentLayoutJS > "$OUT/02-dump.js" 2>&1
cp "$XDG_CONFIG_HOME/bezeltest-markerrc" "$OUT/02-markerrc" 2>/dev/null || echo "(no marker file)" > "$OUT/02-markerrc"

if [ "$MODE" = geometry ]; then
  # which files does the wallpaper plugin really open at this screen size? (read the strace log afterwards)
  for w in BezelTestSvg BezelTestOneSvg BezelTest; do
    plasma-apply-wallpaperimage "$XDG_DATA_HOME/wallpapers/$w" >> "$OUT/03-wallpaper.log" 2>&1; sleep 4
  done
  plasma-apply-wallpaperimage /lab/wp/loose-3000x2000.svg >> "$OUT/03-wallpaper.log" 2>&1; sleep 4
  exit 0
fi

# --- scripting checks through D-Bus evaluateScript -------------------------------------------------
{
echo "== change properties of the existing top panel and read them back"
js 'var p = panels().filter(function (x) { return x.location == "top"; })[0]; p.location = "left"; p.height = 64; p.floating = true; p.lengthMode = "custom"; p.alignment = "right"; p.minimumLength = 400; p.maximumLength = 900; p.offset = 20; p.hiding = "autohide"; p.opacity = "translucent"; print("now: location=" + p.location + " formFactor=" + p.formFactor + " height=" + p.height + " floating=" + p.floating + " lengthMode=" + p.lengthMode + " alignment=" + p.alignment + " min=" + p.minimumLength + " max=" + p.maximumLength + " offset=" + p.offset + " hiding=" + p.hiding + " opacity=" + p.opacity);'
echo "== invalid values"
js 'var p = panels()[0]; p.hiding = "bogus"; p.opacity = "bogus"; p.lengthMode = "bogus"; p.location = "bogus"; print("after bogus: location=" + p.location + " hiding=" + p.hiding + " opacity=" + p.opacity + " lengthMode=" + p.lengthMode);'
echo "== windowsgobelow hiding mode"
js 'var p = panels()[1]; p.hiding = "windowsgobelow"; print("hiding=" + p.hiding); p.hiding = "dodgewindows"; print("hiding=" + p.hiding);'
echo "== add and configure widgets"
js 'var p = panels()[1]; var w = p.addWidget("org.kde.plasma.digitalclock"); w.currentConfigGroup = ["Appearance"]; w.writeConfig("showSeconds", 2); w.writeConfig("customDateFormat", "ddd d"); print("added widget id=" + w.id + " type=" + w.type + " index=" + w.index + " keys=" + w.configKeys.join(",")); var bad = p.addWidget("org.example.does.not.exist"); print("missing widget -> " + bad);'
echo "== desktop widget with geometry"
js 'var d = desktops()[0]; var w = d.addWidget("org.kde.plasma.analogclock", 100, 100, 300, 300); print("desktop widget: " + (w ? w.type + " id=" + w.id : w));'
echo "== wallpaper plugin and image through scripting"
js 'var d = desktops()[0]; d.wallpaperPlugin = "org.kde.image"; d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"]; d.writeConfig("Image", "file:///lab/homes/'"$(basename "$HOME")"'/.local/share/wallpapers/BezelTestSvg/"); d.writeConfig("FillMode", 2); print("Image=" + d.readConfig("Image") + " FillMode=" + d.readConfig("FillMode")); print("known wallpaper plugins: " + Object.keys(knownWallpaperPlugins()).join(","));'
echo "== colour wallpaper plugin"
js 'var d = desktops()[0]; d.wallpaperPlugin = "org.kde.color"; d.currentConfigGroup = ["Wallpaper", "org.kde.color", "General"]; d.writeConfig("Color", "16,16,16"); print("plugin=" + d.wallpaperPlugin + " Color=" + d.readConfig("Color")); d.wallpaperPlugin = "org.kde.image";'
echo "== ConfigFile on arbitrary files"
js 'var c = ConfigFile("kdeglobals"); c.group = "KDE"; print("kdeglobals[KDE] keys before: " + c.keyList.join(",")); c.writeEntry("AnimationDurationFactor", 0.5); print("AnimationDurationFactor=" + c.readEntry("AnimationDurationFactor")); var k = ConfigFile("kwinrc", "Plugins"); k.writeEntry("blurEnabled", true); print("kwinrc[Plugins] keys: " + k.keyList.join(","));'
echo "== misc API"
js 'print("apiVersion? " + (typeof getApiVersion) + "; applicationExists(org.kde.konsole.desktop)=" + applicationExists("org.kde.konsole.desktop") + "; defaultApplication(browser)=" + defaultApplication("browser") + "; userDataPath(config)=" + userDataPath("config") + "; activities=" + activities().length + "; immutability=" + immutability() + "; languageId=" + (typeof languageId !== "undefined" ? languageId : "n/a"));'
echo "== template"
js 'var before = panels().length; var ok = loadTemplate("org.kde.plasma.desktop.emptyPanel"); print("loadTemplate(emptyPanel) -> " + ok + "; panels " + before + " -> " + panels().length);'
echo "== script error reporting"
js 'this is not javascript'
} > "$OUT/03-scripting.txt" 2>&1
sleep 3; snap 03-scripted; js "$PANELS_JS" > "$OUT/03-panels.txt"

# --- wallpaper CLI ------------------------------------------------------------------------------------
{
for arg in "$XDG_DATA_HOME/wallpapers/BezelTest" "$XDG_DATA_HOME/wallpapers/BezelTest/" BezelTest /lab/wp/loose-3000x2000.svg /lab/wp/loose-1920x1080.png /usr/share/wallpapers/Next /nonexistent/file.png; do
  echo "\$ plasma-apply-wallpaperimage $arg"; plasma-apply-wallpaperimage "$arg" 2>&1; echo "[exit $?]"; sleep 1
  js 'var d = desktops()[0]; d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"]; print("  -> Image=" + d.readConfig("Image"));'
done
echo "\$ plasma-apply-wallpaperimage --fill-mode preserveAspectFit /lab/wp/loose-1920x1080.png"; plasma-apply-wallpaperimage --fill-mode preserveAspectFit /lab/wp/loose-1920x1080.png 2>&1; echo "[exit $?]"
js 'var d = desktops()[0]; d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"]; print("  -> Image=" + d.readConfig("Image") + " FillMode=" + d.readConfig("FillMode"));'
} > "$OUT/04-wallpaper-cli.txt" 2>&1
sleep 2; snap 04-wallpaper

# --- back to Breeze -----------------------------------------------------------------------------------
plasma-apply-lookandfeel -a org.kde.breeze.desktop --resetLayout > "$OUT/05-breeze-reset.log" 2>&1; echo "[exit $?]" >> "$OUT/05-breeze-reset.log"
sleep 2; wait_panels 1; sleep 6
snap 05-breeze-reset; js "$PANELS_JS" > "$OUT/05-panels.txt"
for a in 00-default 01-applied 02-applied-reset 03-scripted 04-wallpaper; do :; done
diff -ruN "$OUT/00-default.config" "$OUT/01-applied.config" > "$OUT/00--01.diff"
diff -ruN "$OUT/01-applied.config" "$OUT/02-applied-reset.config" > "$OUT/01--02.diff"
diff -ruN "$OUT/00-default.config" "$OUT/05-breeze-reset.config" > "$OUT/00--05.diff"
wc -l "$OUT"/*.diff "$OUT"/*.txt | sed 's/^/  /'
