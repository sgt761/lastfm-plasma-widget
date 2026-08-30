import QtQuick
import QtQuick.Layouts

import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami

Rectangle {
    id: root

    property string title: ""
    property string artist: ""
    property string album: ""

    readonly property int hPadding: Kirigami.Units.largeSpacing
    readonly property int vPadding: Kirigami.Units.smallSpacing

    implicitHeight: content.implicitHeight + vPadding * 2
    radius: Kirigami.Units.cornerRadius
    color: Qt.alpha(Kirigami.Theme.highlightColor, 0.25)

    RowLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: root.hPadding
        anchors.rightMargin: root.hPadding

        spacing: Kirigami.Units.largeSpacing

        Kirigami.Icon {
            source: "media-playback-start"
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium

            SequentialAnimation on opacity {
                running: true
                loops: Animation.Infinite
                NumberAnimation {
                    to: 0.45
                    duration: 900
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    to: 1.0
                    duration: 900
                    easing.type: Easing.InOutQuad
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            PC.Label {
                text: root.title
                font.weight: Font.Bold
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            PC.Label {
                // Album can be empty on Last.fm
                text: root.album ? root.artist + " · " + root.album : root.artist
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }
}
