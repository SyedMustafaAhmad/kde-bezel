// Prints what a Qt Quick client sees for the screen: the same terms the image wallpaper multiplies (main.qml:81).
import QtQuick
import QtQuick.Window
Window {
    id: w
    visible: true; width: 200; height: 100
    Timer { interval: 1500; running: true; onTriggered: {
        console.log("probe: Screen " + Screen.width + "x" + Screen.height + " Screen.devicePixelRatio=" + Screen.devicePixelRatio + " window dpr=" + w.devicePixelRatio);
        Qt.quit();
    } }
}
