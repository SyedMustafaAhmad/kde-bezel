// E4: ask the real image-wallpaper plugin which file it would load from a package for a set of screen sizes.
// Run inside the rig:  QT_QPA_PLATFORM=offscreen qml6 /repo/e4/pick.qml -- /lab/wp/BezelTest /lab/wp/BezelTestSvg ...
import QtQuick
import org.kde.plasma.wallpapers.image as Wallpaper

Item {
    id: root
    readonly property var sizes: [[2256, 1504], [2880, 1920], [2560, 1600], [1920, 1200], [1920, 1080], [2560, 1440], [3840, 2160],
                                  [3440, 1440], [5120, 1440], [1080, 1920], [1504, 2256], [1024, 768], [1366, 768], [7680, 4320]]
    Component { id: proxyComponent; Wallpaper.MediaProxy {} }
    Component.onCompleted: {
        const args = Qt.application.arguments;
        const sources = args.slice(args.indexOf("--") + 1);
        for (const src of sources) {
            let line = src.replace(/^.*\//, "") + ":";
            for (const s of root.sizes) {
                const p = proxyComponent.createObject(root, { source: src, targetSize: Qt.size(s[0], s[1]) });
                const picked = String(p.modelImage).replace(/^.*contents\//, "");
                line += "\n    " + s[0] + "x" + s[1] + " -> " + picked;
                p.destroy();
            }
            console.log(line);
        }
        Qt.quit();
    }
}
