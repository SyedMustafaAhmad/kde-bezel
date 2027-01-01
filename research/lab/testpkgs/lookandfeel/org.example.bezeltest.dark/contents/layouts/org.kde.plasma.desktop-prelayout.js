// Runs before the layout script (ShellCorona::loadDefaultLayout, Plasma 6.8).
var pre = ConfigFile("bezeltest-markerrc");
pre.group = "PreLayout";
pre.writeEntry("ran", true);
print("BEZELTEST prelayout ran");
