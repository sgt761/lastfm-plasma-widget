var ENDPOINT = "https://ws.audioscrobbler.com/2.0/";

var MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
  "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

function fetchRecentTracks(apiKey, user, limit, onOk, onError) {
  if (!apiKey || !user) {
    onError("Missing username or API key");
    return;
  }

  var url = ENDPOINT
    + "?method=user.getrecenttracks"
    + "&user=" + encodeURIComponent(user)
    + "&api_key=" + encodeURIComponent(apiKey)
    + "&format=json"
    + "&limit=" + limit;

  var xhr = new XMLHttpRequest();
  xhr.open("GET", url);

  xhr.onreadystatechange = function () {
    if (xhr.readyState !== XMLHttpRequest.DONE)
      return;

    if (xhr.status === 0) {
      onError("Error. Check your connection.");
      return;
    }

    var data;
    try {
      data = JSON.parse(xhr.responseText);
    } catch (e) {
      onError("Error:" + xhr.status);
      return;
    }

    if (data.error) {
      onError(data.message || ("Last.fm error " + data.error));
      return;
    }

    if (!data.recenttracks) {
      onError("Unexpected response from Last.fm");
      return;
    }

    onOk(parseTracks(data.recenttracks.track));
  };

  xhr.send();
}

function parseTracks(raw) {
  if (!raw)
    return [];

  var list = Array.isArray(raw) ? raw : [raw];
  var out = [];
  for (var i = 0; i < list.length; i++)
    out.push(parseTrack(list[i]));
  return out;
}

function parseTrack(t) {
  var attr = t["@attr"] || {};
  var playing = attr.nowplaying === "true" || attr.nowplaying === true;

  return {
    title: t.name || "",
    artist: (t.artist && (t.artist["#text"] || t.artist.name)) || "",
    album: (t.album && t.album["#text"]) || "",
    time: playing ? "" : formatTime(t.date),
    nowPlaying: playing,
    url: t.url || ""
  };
}

function formatTime(date) {
  // Made this way of formatting so the user can know if the scrobble was today or any other day
  if (!date || !date.uts)
    return "";

  var d = new Date(parseInt(date.uts, 10) * 1000);
  var now = new Date();
  var minutes = Math.floor((now.getTime() - d.getTime()) / 60000);

  if (minutes < 1)
    return "now";
  if (minutes < 60)
    return minutes + "m ago";

  var hhmm = pad2(d.getHours()) + ":" + pad2(d.getMinutes());

  if (sameDay(d, now))
    return hhmm;

  var yesterday = new Date(now.getTime());
  yesterday.setDate(yesterday.getDate() - 1);
  if (sameDay(d, yesterday))
    return "yst " + hhmm;

  return d.getDate() + " " + MONTHS[d.getMonth()];
}

function pad2(n) {
  return ("0" + n).slice(-2);
}

function sameDay(a, b) {
  return a.getFullYear() === b.getFullYear()
    && a.getMonth() === b.getMonth()
    && a.getDate() === b.getDate();
}
