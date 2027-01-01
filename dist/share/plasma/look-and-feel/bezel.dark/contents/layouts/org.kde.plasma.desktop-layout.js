// Bezel's panel: one floating bar at the bottom, launcher on the left, tasks in the middle, tray and clock on the right.
// Stock widgets only. Sizes come from the font's grid unit and the screen, never from fixed pixels.
// `bezelPinned` (optional) carries the pinned applications of the panel this one replaces.
function bezelPanel(pinned) {
    var panel = new Panel;
    panel.location = "bottom";
    panel.height = 2 * Math.ceil(gridUnit * 2.5 / 2);
    panel.floating = true;
    panel.hiding = "none";

    // Ultrawide screens: keep the bar within arm's reach instead of stretching it edge to edge.
    var geo = screenGeometry(panel.screen);
    var widest = Math.ceil(geo.height * 21 / 9);
    if (geo.width > widest) {
        panel.alignment = "center";
        panel.minimumLength = widest;
        panel.maximumLength = widest;
    }

    var launcher = panel.addWidget("org.kde.plasma.kickoff");
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", "bezel-launcher");

    panel.addWidget("org.kde.plasma.panelspacer");
    var tasks = panel.addWidget("org.kde.plasma.icontasks");
    if (pinned && pinned.length) {
        tasks.currentConfigGroup = ["General"];
        tasks.writeConfig("launchers", pinned);
    }
    panel.addWidget("org.kde.plasma.panelspacer");

    // Input methods, for the languages Plasma's own default panel adds them for.
    var ime = ["as", "bn", "bo", "brx", "doi", "gu", "hi", "ja", "kn", "ko", "kok", "ks", "lep", "mai", "ml", "mni", "mr",
               "ne", "or", "pa", "sa", "sat", "sd", "si", "ta", "te", "th", "ur", "vi", "zh_CN", "zh_TW"];
    if (ime.indexOf(languageId) !== -1) {
        panel.addWidget("org.kde.plasma.kimpanel");
    }
    panel.addWidget("org.kde.plasma.systemtray");
    panel.addWidget("org.kde.plasma.digitalclock");
    panel.addWidget("org.kde.plasma.showdesktop");
    return panel;
}

bezelPanel();
var all = desktopsForActivity(currentActivity());
for (var i = 0; i < all.length; i++) {
    all[i].wallpaperPlugin = "org.kde.image";
}
