#!/usr/bin/env bash
# Prints CastMe/Moonlight settings and display info, and copies the output to the clipboard
# so it can be pasted straight into the chat with Cmd+V.
# Usage: bash doctor.sh                 (read only, copies to clipboard)
#        bash doctor.sh 10.100.102.5    (also sends the output to the PC over the LAN)
#        bash doctor.sh fps 120         (also sets the saved frame rate; quit CastMe first)
PC=""; case "${1:-}" in *.*.*.*) PC="$1"; shift;; esac
{
  echo "== macOS: $(sw_vers -productVersion) / $(uname -m)"
  D="$(defaults domains | tr ',' '\n' | grep -i moonlight | head -1 | xargs)"
  echo "== settings domain: ${D:-NOT FOUND}"
  if [ "${1:-}" = "fps" ] && [ -n "${2:-}" ] && [ -n "$D" ]; then
    defaults write "$D" fps -int "$2"; echo "== set fps to $2"
  fi
  [ -n "$D" ] && defaults read "$D" 2>&1 | head -40
  echo "== displays"
  system_profiler SPDisplaysDataType 2>/dev/null | grep -E "Resolution|Refresh|Connection Type|Display Type|^        [A-Za-z]" | head -20
} > /tmp/castme-doctor.txt 2>&1
cat /tmp/castme-doctor.txt; pbcopy < /tmp/castme-doctor.txt
if [ -n "$PC" ]; then
  # UDP 48002 is already open for CastMe on the PC (local network only).
  { echo "== from $(scutil --get ComputerName 2>/dev/null)"; cat /tmp/castme-doctor.txt; echo "== END"; } | nc -u -w1 "$PC" 48002
  echo "Sent to $PC."
fi
echo
echo "Copied to the clipboard. Paste it in the chat with Cmd+V."
