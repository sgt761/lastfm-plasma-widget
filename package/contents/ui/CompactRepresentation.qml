import QtQuick
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami

MouseArea {
    id: root

    property var applet: null
    property string currentTitle: ""

    readonly property bool isHorizontal: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
    readonly property bool showText: isHorizontal && currentTitle !== ""

    Layout.minimumWidth: isHorizontal ? content.implicitWidth : Kirigami.Units.iconSizes.small
    Layout.preferredWidth: Layout.minimumWidth
    Layout.minimumHeight: isHorizontal ? Kirigami.Units.iconSizes.small : width

    hoverEnabled: true

    // Without this the click closes and reopens the popup in one event
    property bool wasExpanded: false
    onPressed: wasExpanded = root.applet ? root.applet.expanded : false
    onClicked: if (root.applet) root.applet.expanded = !wasExpanded

    RowLayout {
        id: content
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Icon {
            source: "media-playback-start"
            active: root.containsMouse
            Layout.fillHeight: true
            Layout.preferredWidth: height
        }

        PC.Label {
            visible: root.showText
            text: root.currentTitle
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            Layout.fillWidth: true
            // Cap so a long title doesn't eat half the panel
            Layout.preferredWidth: Math.min(implicitWidth, Kirigami.Units.gridUnit * 12)
        }
    }
}
