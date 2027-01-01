// E6: does a Plasma Style that ships one SVG fall back to the default style for everything else?
// Run: QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qml /repo/e6/svgfallback.qml   (after plasmarc [Theme] name=bezeltest-min is set)
import QtQuick
import org.kde.ksvg as KSvg
import org.kde.plasma.core as PlasmaCore

Item {
    PlasmaCore.Theme { id: theme }   // Plasma::Theme wires KSvg up to plasma/desktoptheme + plasmarc
    KSvg.Svg { id: own; imagePath: "widgets/panel-background" }
    KSvg.Svg { id: inherited; imagePath: "widgets/button" }
    KSvg.Svg { id: missing; imagePath: "widgets/does-not-exist" }
    Component.onCompleted: {
        console.log("theme name:", theme.themeName);
        console.log("widgets/panel-background valid=" + own.isValid() + " fromCurrentImageSet=" + own.fromCurrentImageSet + " size=" + own.size);
        console.log("widgets/button           valid=" + inherited.isValid() + " fromCurrentImageSet=" + inherited.fromCurrentImageSet + " size=" + inherited.size);
        console.log("widgets/does-not-exist   valid=" + missing.isValid() + " fromCurrentImageSet=" + missing.fromCurrentImageSet);
        Qt.quit();
    }
}
