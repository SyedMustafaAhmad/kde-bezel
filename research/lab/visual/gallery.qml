// gallery.qml - every common Plasma control on a dialog background, for judging a Plasma Style. Run: qml6 gallery.qml
import QtQuick
import QtQuick.Layouts
import org.kde.ksvg as KSvg
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
Window {
    visible: true; width: 760; height: 520; color: "transparent"; flags: Qt.FramelessWindowHint
    KSvg.FrameSvgItem { anchors.fill: parent; imagePath: "solid/dialogs/background" }
    GridLayout {
        anchors.fill: parent; anchors.margins: 16; columns: 3; columnSpacing: 24
        PlasmaExtras.PlasmoidHeading { Layout.columnSpan: 3; Layout.fillWidth: true; RowLayout { anchors.fill: parent; PlasmaExtras.Heading { text: "Heading"; level: 2; Layout.fillWidth: true } PC3.ToolButton { icon.name: "configure"; checked: true } PC3.ToolButton { icon.name: "window-pin" } } }
        ColumnLayout { PC3.Button { text: "Button" } PC3.Button { text: "Checked"; checked: true } PC3.Button { text: "Disabled"; enabled: false } PC3.ToolButton { text: "ToolButton down"; down: true } PC3.ComboBox { model: ["Combo box"] } PC3.SpinBox {} }
        ColumnLayout { PC3.TextField { placeholderText: "Text field" } PC3.TextField { text: "Focused"; focus: true; Component.onCompleted: forceActiveFocus() } PC3.CheckBox { text: "Check"; checked: true } PC3.RadioButton { text: "Radio"; checked: true } PC3.Switch { text: "Switch on"; checked: true } PC3.Switch { text: "Switch off" } }
        ColumnLayout { PC3.Slider { value: .6; Layout.fillWidth: true } PC3.ProgressBar { value: .4; Layout.fillWidth: true } PC3.ProgressBar { indeterminate: true; Layout.fillWidth: true }
            PC3.TabBar { Layout.fillWidth: true; PC3.TabButton { text: "One" } PC3.TabButton { text: "Two" } } KSvg.SvgItem { imagePath: "widgets/line"; elementId: "horizontal-line"; Layout.fillWidth: true; Layout.preferredHeight: 2 }
            RowLayout { PC3.BusyIndicator {} KSvg.FrameSvgItem { imagePath: "widgets/viewitem"; prefix: "hover"; implicitWidth: 50; implicitHeight: 40 } KSvg.FrameSvgItem { imagePath: "widgets/viewitem"; prefix: "selected"; implicitWidth: 50; implicitHeight: 40 } } }
        PC3.ScrollView { Layout.columnSpan: 3; Layout.fillWidth: true; Layout.fillHeight: true; PC3.ScrollBar.vertical.policy: PC3.ScrollBar.AlwaysOn
            contentItem: ListView { model: 12; clip: true; currentIndex: 1; highlight: PlasmaExtras.Highlight {} delegate: PC3.ItemDelegate { width: ListView.view.width; text: "List entry " + (index+1); highlighted: index === 1; down: index === 3 } } }
    }
}
