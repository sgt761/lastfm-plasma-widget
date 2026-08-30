#!/usr/bin/env bash
#
#   ./reload.sh            reinstall and open a standalone window.
#   ./reload.sh --panel    reinstall and restart plasmashell, for the widget
#                          sitting on the desktop or a panel. use it to reload the widget in your desktop
#   ./reload.sh --install  reinstall only. This just reinstall the widget.
#
set -euo pipefail

cd "$(dirname "$0")"

MODE="${1:-window}"

case "$MODE" in
window | --panel | --install) ;;
*)
  echo "usage: $0 [--panel | --install]" >&2
  exit 1
  ;;
esac

ID=$(grep -oP '"Id"\s*:\s*"\K[^"]+' package/metadata.json)
if [[ -z "$ID" ]]; then
  echo "error: could not read Id from package/metadata.json" >&2
  exit 1
fi

echo "-> installing $ID"
kpackagetool6 --type Plasma/Applet --upgrade package

case "$MODE" in
--panel)
  systemctl --user restart plasma-plasmashell
  echo "Done."
  ;;

--install)
  echo "Done. Check your installation."
  ;;

window)
  pkill -f "plasmawindowed $ID" 2>/dev/null || true
  echo "-> opening $ID  (Ctrl+C to close)"
  plasmawindowed "$ID"
  ;;
esac
