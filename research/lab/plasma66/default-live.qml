// One long-running process (like plasmashell): which default wallpaper package does a NEW desktop get before and after the theme is switched?
//   qml6 default-live.qml    asks at 0.5 s and then every 4 s, five times; default-live.sh switches themes in between
import QtQuick
import org.kde.plasma.wallpapers.image as Wallpaper
Item {
    id: root
    property int n: 0
    Component { id: c; Wallpaper.MediaProxy {} }
    Timer { interval: root.n ? 4000 : 500; repeat: true; running: true
        onTriggered: { const p = c.createObject(root, { source: "", targetSize: Qt.size(1920, 1200) });
            console.log("ask " + root.n + ": " + String(p.source)); if (++root.n === 5) Qt.quit(); } }
}
