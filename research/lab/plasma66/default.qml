// Which package does the image wallpaper plug-in use when Image is empty?  qml6 default.qml
import QtQuick
import org.kde.plasma.wallpapers.image as Wallpaper
Item {
    Component { id: c; Wallpaper.MediaProxy {} }
    Component.onCompleted: {
        const p = c.createObject(this, { source: "", targetSize: Qt.size(1920, 1200) });
        console.log("default -> source=" + p.source + "  file=" + String(p.modelImage).replace(/^.*contents\//, "").replace(/\?.*/, ""));
        Qt.quit();
    }
}
