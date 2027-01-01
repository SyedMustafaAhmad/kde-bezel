// Drive the Dark Mode switch of the "Brightness and Color" applet (powerdevil, applets/brightness/plugin/darkmodecontrol.cpp)
// without the applet:  qml toggle.qml -- read | on | off
import QtQuick
import org.kde.plasma.private.brightnesscontrolplugin

Item {
    Component.onCompleted: {
        const args = Qt.application.arguments;
        const cmd = args[args.indexOf("--") + 1];
        console.log("before: darkMode=" + DarkModeControl.darkMode + " currentTheme='" + DarkModeControl.currentTheme + "' otherTheme='" + DarkModeControl.otherTheme + "'");
        if (cmd === "on") DarkModeControl.darkMode = true;
        if (cmd === "off") DarkModeControl.darkMode = false;
        quitTimer.start();
    }
    Timer { id: quitTimer; interval: 300; onTriggered: Qt.quit() }
}
