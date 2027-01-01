import QtQuick

Rectangle {
    id: root
    color: "#101010"
    property int stage
    Text {
        anchors.centerIn: parent
        color: "#ff7800"
        text: "Bezel test splash, stage " + root.stage
    }
}
