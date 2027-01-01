// default-wallpaper.qml - which default wallpaper does Plasma's own image plug-in resolve right now (empty Image setting)?
import QtQuick
import org.kde.plasma.wallpapers.image as W
Item {
    W.MediaProxy { id: m; source: ""; targetSize: Qt.size(1920, 1200) }
    Component.onCompleted: t.start()
    Timer { id: t; interval: 400; onTriggered: { console.log("default wallpaper: " + m.modelImage); Qt.quit() } }
}
