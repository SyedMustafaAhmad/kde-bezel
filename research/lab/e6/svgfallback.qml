// E6: does a Plasma Style that ships one SVG fall back to the default style for everything else?
// Run: QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qml /repo/e6/svgfallback.qml -- bezeltest-min
import QtQuick
import org.kde.ksvg as KSvg

Item {
    KSvg.Svg { id: own; imagePath: "widgets/panel-background" }
    KSvg.Svg { id: inherited; imagePath: "widgets/button" }
    KSvg.Svg { id: missing; imagePath: "widgets/does-not-exist" }
    function report(label) {
        console.log(label + ": imageSet=" + KSvg.ImageSet.imageSetName + " basePath=" + KSvg.ImageSet.basePath);
        console.log("   widgets/panel-background valid=" + own.isValid() + " fromCurrentImageSet=" + own.fromCurrentImageSet + " size=" + own.size + " hasElement(center)=" + own.hasElement("center"));
        console.log("   widgets/button           valid=" + inherited.isValid() + " fromCurrentImageSet=" + inherited.fromCurrentImageSet + " size=" + inherited.size);
        console.log("   widgets/does-not-exist   valid=" + missing.isValid());
    }
    Component.onCompleted: {
        const args = Qt.application.arguments;
        const name = args[args.indexOf("--") + 1];
        KSvg.ImageSet.basePath = "plasma/desktoptheme/";
        KSvg.ImageSet.imageSetName = "default";
        report("stock style");
        KSvg.ImageSet.imageSetName = name;
        report("test style");
        Qt.quit();
    }
}
