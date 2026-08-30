pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

PlasmaExtras.Representation {
    id: view

    property var applet: null

    Layout.minimumWidth: Kirigami.Units.gridUnit * 30
    Layout.minimumHeight: Kirigami.Units.gridUnit * 16

    readonly property int titleWidth: Kirigami.Units.gridUnit * 9
    readonly property int albumWidth: Kirigami.Units.gridUnit * 8
    readonly property int artistWidth: Kirigami.Units.gridUnit * 6
    readonly property int timeWidth: Kirigami.Units.gridUnit * 6

    readonly property int rowPadding: Kirigami.Units.smallSpacing

    readonly property string appletState: applet ? applet.appletState : "loading"
    readonly property bool hasData: applet ? applet.hasData : false

    readonly property bool showTable: appletState === "ok" || hasData

    readonly property bool showBanner: applet !== null && applet.hasNowPlaying && applet.nowPlayingStyle === 0

    PlasmaExtras.PlaceholderMessage {
        anchors.centerIn: parent
        width: parent.width - Kirigami.Units.gridUnit * 4
        visible: !view.showTable

        iconName: view.appletState === "error" ? "dialog-error" : view.appletState === "unconfigured" ? "configure" : "download"

        text: view.appletState === "error" ? i18n("Could not load") : view.appletState === "unconfigured" ? i18n("Connect your Last.fm account") : i18n("Loading…")

        explanation: view.appletState === "error" ? (view.applet ? view.applet.errorMessage : "") : view.appletState === "unconfigured" ? i18n("You need your username and an API key.") : ""

        helpfulAction: QQC2.Action {
            text: i18n("Configure…")
            icon.name: "configure"
            enabled: view.appletState === "unconfigured" || view.appletState === "error"
            onTriggered: Plasmoid.internalAction("configure").trigger()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.smallSpacing
        visible: view.showTable

        RowLayout {
            Layout.fillWidth: true
            visible: view.appletState === "error" && view.hasData
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                source: "dialog-warning"
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
            PC.Label {
                text: i18n("Not updated: %1", view.applet ? view.applet.errorMessage : "")
                font: Kirigami.Theme.smallFont
                color: Kirigami.Theme.neutralTextColor
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        NowPlaying {
            Layout.fillWidth: true
            visible: view.showBanner
            title: view.applet ? view.applet.npTitle : ""
            artist: view.applet ? view.applet.npArtist : ""
            album: view.applet ? view.applet.npAlbum : ""
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            Layout.leftMargin: view.rowPadding
            Layout.rightMargin: view.rowPadding
            spacing: Kirigami.Units.largeSpacing

            PC.Label {
                text: i18n("Title")
                font: Kirigami.Theme.smallFont
                opacity: 0.6
                Layout.fillWidth: true
                Layout.preferredWidth: view.titleWidth
            }
            PC.Label {
                text: i18n("Album")
                font: Kirigami.Theme.smallFont
                opacity: 0.6
                Layout.fillWidth: true
                Layout.preferredWidth: view.albumWidth
            }
            PC.Label {
                text: i18n("Artist")
                font: Kirigami.Theme.smallFont
                opacity: 0.6
                Layout.fillWidth: true
                Layout.preferredWidth: view.artistWidth
            }
            PC.Label {
                text: i18n("Time")
                font: Kirigami.Theme.smallFont
                opacity: 0.6
                horizontalAlignment: Text.AlignRight
                Layout.preferredWidth: view.timeWidth
            }
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 0

            model: view.applet ? view.applet.history : null

            delegate: TrackRow {
                width: list.width
                titleWidth: view.titleWidth
                albumWidth: view.albumWidth
                artistWidth: view.artistWidth
                timeWidth: view.timeWidth
            }
        }
    }
}
