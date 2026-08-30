# Last.fm widget for Plasma 6

A simple Plasma 6 widget that shows your recent Last.fm scrobbles and your now playing track.

## Features

- Shows the title, album, and artist of your last scrobbles
- Display the "Now Playing" track as a highlighted block, a regular table row, or just hide it
- Use it as a desktop widget or just an icon that shows what's playing right now

## Install

### From the KDE Store

Right click the desktop or a panel -> Add Widgets -> Get New Widgets -> search for "Last.fm widget".

### From a release

    kpackagetool6 --type Plasma/Applet --install io.github.sgt761.lastfmwidget-*.plasmoid

### From source

    git clone https://github.com/sgt761/lastfm-widget
    cd lastfm-widget
    ./reload.sh --install

## Setup

You need a Last.fm username and an API key.

1. Create a key at <https://www.last.fm/api/account/create>
2. Right click the widget, then **Configure Last.fm**
3. Enter your username and your key. You can use **Test connection** to confirm the connection works.

## Requirements

- Plasma 6.0+
- Qt 6

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
