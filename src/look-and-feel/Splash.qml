/*
    SPDX-FileCopyrightText: Bezel contributors
    SPDX-License-Identifier: GPL-3.0-or-later

    The bezel drops onto the screen frame while the session starts. Holds still when animations are off.
*/
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root

    property int stage
    readonly property color ink: "@TEXT@"
    readonly property color accent: "@ACCENT@"
    readonly property bool still: Kirigami.Units.longDuration <= 1
    readonly property real unit: Math.round(Math.min(width, height) / 90)

    color: "@GROUND@"

    onStageChanged: {
        if (stage === 2) {
            content.opacity = 1;
        } else if (stage === 5) {
            content.opacity = 0;
        }
    }

    Item {
        id: content
        anchors.centerIn: parent
        width: root.unit * 15
        height: root.unit * 13
        opacity: 0
        Behavior on opacity {
            NumberAnimation { duration: Kirigami.Units.veryLongDuration; easing.type: Easing.InOutQuad }
        }

        // The screen frame
        Rectangle {
            x: 0
            y: root.unit * 3.4
            width: root.unit * 12
            height: root.unit * 9.2
            radius: root.unit * 1.9
            color: "transparent"
            border.color: root.ink
            border.width: root.unit * 1.5
        }

        // The bezel, with a gap of ground colour around it so that it reads as the part in front
        Rectangle {
            id: bezel
            property real offset: 0
            x: root.unit * 1.4
            y: -root.unit * 0.6 - offset
            width: root.unit * 14
            height: root.unit * 11
            radius: root.unit * 2.9
            color: root.color
            Rectangle {
                anchors.fill: parent
                anchors.margins: root.unit
                radius: root.unit * 1.9
                color: root.color
                border.color: root.accent
                border.width: root.unit * 1.5
            }
            SequentialAnimation on offset {
                id: lift
                running: !root.still
                loops: Animation.Infinite
                NumberAnimation { from: 0; to: root.unit * 1.2; duration: 900; easing.type: Easing.InOutSine }
                NumberAnimation { from: root.unit * 1.2; to: 0; duration: 900; easing.type: Easing.InOutSine }
            }
        }
    }

    // Progress: six module slots, one filled per start-up stage
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.74
        spacing: root.unit
        opacity: content.opacity
        Repeater {
            model: 6
            Rectangle {
                required property int index
                width: root.unit * 2
                height: Math.max(3, root.unit * 0.55)
                radius: height / 2
                color: index < root.stage ? root.accent : root.ink
                opacity: index < root.stage ? 1 : 0.18
                Behavior on color { ColorAnimation { duration: Kirigami.Units.longDuration } }
            }
        }
    }
}
