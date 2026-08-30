import QtQuick
import QtQuick.Controls as QQC2

import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

import "../code/lastfm.js" as LastFm

KCM.SimpleKCM {
    id: root

    title: i18n("Account")

    property alias cfg_username: usernameField.text
    property alias cfg_apiKey: apiKeyField.text
    property alias cfg_trackCount: countSpin.value
    property alias cfg_refreshInterval: intervalSpin.value
    property alias cfg_nowPlayingStyle: nowPlayingCombo.currentIndex

    property string cfg_usernameDefault: ""
    property string cfg_apiKeyDefault: ""
    property int cfg_trackCountDefault: 5
    property int cfg_refreshIntervalDefault: 60
    property int cfg_nowPlayingStyleDefault: 0

    property string testResult: ""
    property bool testOk: false

    Kirigami.FormLayout {

        QQC2.TextField {
            id: usernameField
            Kirigami.FormData.label: i18n("Last.fm username:")
            placeholderText: i18n("your-username")
        }

        QQC2.TextField {
            id: apiKeyField
            Kirigami.FormData.label: i18n("API key:")
            placeholderText: i18n("32 hexadecimal characters")
        }

        QQC2.Label {
            text: i18n("Get one for free at last.fm/api/account/create")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        QQC2.SpinBox {
            id: countSpin
            Kirigami.FormData.label: i18n("Tracks to show:")
            from: 1
            to: 20
        }

        QQC2.SpinBox {
            id: intervalSpin
            Kirigami.FormData.label: i18n("Refresh every:")
            from: 10
            to: 3600
            stepSize: 10
            textFromValue: function (value) {
                return i18n("%1 seconds", value);
            }
            valueFromText: function (text) {
                return parseInt(text, 10) || 60;
            }
        }

        QQC2.ComboBox {
            id: nowPlayingCombo
            Kirigami.FormData.label: i18n("Now playing:")
            model: [i18n("Highlighted block"), i18n("A row like any other"), i18n("Hidden")]
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        QQC2.Button {
            Kirigami.FormData.label: i18n("Check:")
            text: i18n("Test connection")
            icon.name: "network-connect"
            enabled: usernameField.text !== "" && apiKeyField.text !== ""
            onClicked: {
                root.testResult = i18n("Checking…");
                root.testOk = false;
                LastFm.fetchRecentTracks(apiKeyField.text, usernameField.text, 1, function (tracks) {
                    root.testOk = true;
                    root.testResult = tracks.length > 0 ? i18n("Works. Last track: %1", tracks[0].title) : i18n("Connected, but no scrobbles found.");
                }, function (msg) {
                    root.testOk = false;
                    root.testResult = msg;
                });
            }
        }

        QQC2.Label {
            text: root.testResult
            visible: text !== ""
            wrapMode: Text.WordWrap
            color: root.testOk ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.neutralTextColor
        }
    }
}
