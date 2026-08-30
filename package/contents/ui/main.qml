pragma ComponentBehavior: Bound

import QtQuick

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

import "../code/lastfm.js" as LastFm

PlasmoidItem {
    id: root

    readonly property string apiKey:   Plasmoid.configuration.apiKey
    readonly property string username: Plasmoid.configuration.username
    readonly property int    trackCount: Plasmoid.configuration.trackCount

    // 0 = highlighted block above the table, 1 = a row like any other,
    // 2 = hidden. Style 1 is handled here rather than in the view because it
    // changes what goes into the model
    readonly property int nowPlayingStyle: Plasmoid.configuration.nowPlayingStyle || 0

    // "unconfigured" | "loading" | "ok" | "error".  Not called "state"
    // because Item already has one
    property string appletState: "loading"
    property string errorMessage: ""

    // Once we've loaded something, a later network failure keeps showing it
    // rather than blanking the widget
    property bool hasData: false

    property bool requestInFlight: false
    property double lastFetch: 0

    property bool   hasNowPlaying: false
    property string npTitle:  ""
    property string npArtist: ""
    property string npAlbum:  ""

    property ListModel history: ListModel { }

    function refresh() {
        if (!apiKey || !username) {
            appletState = "unconfigured";
            hasData = false;
            return;
        }

        if (requestInFlight)
            return;

        requestInFlight = true;
        lastFetch = Date.now();

        // trackCount + 1 because a now-playing track occupies one slot of the
        // response without belonging to the history
        LastFm.fetchRecentTracks(apiKey, username, trackCount + 1,
            function (tracks) {
                root.requestInFlight = false;
                root.applyTracks(tracks);
            },
            function (msg) {
                root.requestInFlight = false;
                root.appletState = "error";
                root.errorMessage = msg;
                // history is left alone on purpose
            });
    }

    function applyTracks(tracks) {
        history.clear();
        hasNowPlaying = false;
        npTitle = ""; npArtist = ""; npAlbum = "";

        var placed = 0;
        for (var i = 0; i < tracks.length; i++) {
            var t = tracks[i];

            if (t.nowPlaying && !hasNowPlaying) {
                hasNowPlaying = true;
                npTitle  = t.title;
                npArtist = t.artist;
                npAlbum  = t.album;

                // As a row it goes on top of the table, and doesn't count
                // against trackCount: switching style shouldn't change how
                // much history you see
                if (nowPlayingStyle === 1)
                    append(t, true);

                continue;
            }

            if (placed < trackCount) {
                append(t, false);
                placed++;
            }
        }

        errorMessage = "";
        appletState = "ok";
        hasData = true;
    }

    function append(t, playing) {
        history.append({
            title:      t.title,
            album:      t.album,
            artist:     t.artist,
            time:       t.time,
            nowPlaying: playing
        });
    }

    // Opening the popup is when you most want fresh data. The 5s guard stops
    // a burst if it's opened and closed repeatedly
    onExpandedChanged: {
        if (root.expanded && Date.now() - lastFetch > 5000)
            refresh();
    }

    onApiKeyChanged:          refresh()
    onUsernameChanged:        refresh()
    onTrackCountChanged:      refresh()
    onNowPlayingStyleChanged: refresh()

    Timer {
        // Floor of 10s so a hand-edited config can't hammer the API
        interval: Math.max(10, Plasmoid.configuration.refreshInterval) * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    toolTipMainText: hasNowPlaying ? npTitle : "Last.fm"
    toolTipSubText: hasNowPlaying
                    ? npArtist
                    : (username ? i18n("Nothing playing") : i18n("Not configured"))

    // A panel is the only place the table genuinely doesn't fit. Checked by
    // exclusion because FormFactor has five values and plasmawindowed
    // reports something other than Planar
    readonly property bool inPanel:
        Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        || Plasmoid.formFactor === PlasmaCore.Types.Vertical

    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation

    compactRepresentation: CompactRepresentation {
        applet: root
        currentTitle: root.hasNowPlaying ? root.npTitle : ""
    }

    fullRepresentation: FullRepresentation {
        applet: root
    }
}
