import QtQuick
import QtQuick.Layouts

import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami

Rectangle {
    id: row

    property int titleWidth:  Kirigami.Units.gridUnit * 9
    property int albumWidth:  Kirigami.Units.gridUnit * 8
    property int artistWidth: Kirigami.Units.gridUnit * 6
    property int timeWidth:   Kirigami.Units.gridUnit * 6

    required property int index
    required property bool nowPlaying
    required property string title
    required property string album
    required property string artist
    required property string time

    readonly property int hPadding: Kirigami.Units.smallSpacing
    readonly property int vPadding: Kirigami.Units.smallSpacing

    implicitHeight: content.implicitHeight + vPadding * 2
    radius: Kirigami.Units.cornerRadius

    color: nowPlaying ? Qt.alpha(Kirigami.Theme.highlightColor, 0.25)
         : index % 2 === 1 ? Qt.alpha(Kirigami.Theme.textColor, 0.07)
                           : "transparent"

    RowLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: row.hPadding
        anchors.rightMargin: row.hPadding

        spacing: Kirigami.Units.largeSpacing

        PC.Label {
            text: row.title
            elide: Text.ElideRight
            font.weight: row.nowPlaying ? Font.Bold : Font.Normal
            Layout.fillWidth: true
            Layout.preferredWidth: row.titleWidth
        }
        PC.Label {
            text: row.album
            elide: Text.ElideRight
            opacity: 0.8
            Layout.fillWidth: true
            Layout.preferredWidth: row.albumWidth
        }
        PC.Label {
            text: row.artist
            elide: Text.ElideRight
            opacity: 0.8
            Layout.fillWidth: true
            Layout.preferredWidth: row.artistWidth
        }
        PC.Label {
            text: row.nowPlaying ? i18n("now playing") : row.time
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            opacity: row.nowPlaying ? 1.0 : 0.6
            Layout.preferredWidth: row.timeWidth
        }
    }
}
