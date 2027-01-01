// Bezel lab test layout: a thin top bar plus a floating, centred dock.
print("BEZELTEST layout start; screenCount=" + screenCount + " gridUnit=" + gridUnit);

var top = new Panel;
top.location = "top";
top.height = 28;
top.floating = false;
top.lengthMode = "fill";
top.hiding = "none";
top.opacity = "opaque";
top.addWidget("org.kde.plasma.kickoff");
top.addWidget("org.kde.plasma.panelspacer");
var clock = top.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", false);
clock.writeConfig("use24hFormat", 2);
top.addWidget("org.kde.plasma.panelspacer");
top.addWidget("org.kde.plasma.systemtray");

var dock = new Panel;
dock.location = "bottom";
dock.height = 56;
dock.floating = true;
dock.lengthMode = "fit";
dock.alignment = "center";
dock.hiding = "dodgewindows";
dock.opacity = "translucent";
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", ["applications:org.kde.konsole.desktop", "applications:systemsettings.desktop"]);

// Screen-geometry logic, the same kind the stock defaultPanel template uses.
var geo = screenGeometry(top.screen);
print("BEZELTEST screenGeometry=" + geo.width + "x" + geo.height + " formFactor=" + top.formFactor);
var marker = ConfigFile("bezeltest-markerrc");
marker.group = "Layout";
marker.writeEntry("ran", true);
marker.writeEntry("screenGeometry", geo.width + "x" + geo.height);
marker.writeEntry("aspectClass", geo.width / geo.height > 2 ? "ultrawide" : (geo.width < geo.height ? "portrait" : "normal"));
if (geo.width / geo.height > 2) {
    // ultrawide: constrain the top bar like the stock template does
    top.lengthMode = "custom";
    top.alignment = "center";
    top.minimumLength = Math.ceil(geo.height * 16 / 9);
    top.maximumLength = Math.ceil(geo.height * 16 / 9);
}

// Can a layout script write to an unrelated config file?
var k = ConfigFile("kwinrc");
k.group = "Plugins";
k.writeEntry("bezeltestWrittenByLayoutScript", true);

var desktopsArray = desktopsForActivity(currentActivity());
for (var j = 0; j < desktopsArray.length; j++) {
    desktopsArray[j].wallpaperPlugin = "org.kde.image";
}
print("BEZELTEST layout end; panels=" + panels().length);
