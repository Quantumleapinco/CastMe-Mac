#!/usr/bin/env bash
# Prints CastMe/Moonlight settings and display info, and copies the output to the clipboard
# so it can be pasted straight into the chat with Cmd+V.
# Usage: bash doctor.sh            (read only)
#        bash doctor.sh fps 120    (also sets the saved frame rate; quit CastMe first)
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
} | tee /dev/stderr | pbcopy
echo
echo "Copied to the clipboard. Paste it in the chat with Cmd+V."
