#!/usr/bin/env bash
# Publish a built place with the Open Cloud Place Publishing API.
#
#   ROBLOX_API_KEY=... SL_UNIVERSE_ID=... SL_PLACE_ID=... tools/publish.sh <place.rbxl>
#
# Skips cleanly (exit 0, with a notice) when any of the three is empty.
# The key is only sent in the x-api-key header and is never printed.
set -euo pipefail

file="${1:?usage: publish.sh <place.rbxl>}"

missing=""
[ -n "${ROBLOX_API_KEY:-}" ] || missing="$missing ROBLOX_API_KEY"
[ -n "${SL_UNIVERSE_ID:-}" ] || missing="$missing SL_UNIVERSE_ID"
[ -n "${SL_PLACE_ID:-}" ] || missing="$missing SL_PLACE_ID"
if [ -n "$missing" ]; then
  echo "::notice::Skipping publish. Not set:$missing"
  exit 0
fi

case "$SL_UNIVERSE_ID" in (*[!0-9]*) echo "::error::SL_UNIVERSE_ID must be numeric" >&2; exit 1;; esac
case "$SL_PLACE_ID" in (*[!0-9]*) echo "::error::SL_PLACE_ID must be numeric" >&2; exit 1;; esac
if [ ! -f "$file" ]; then
  echo "::error::Place file not found: $file" >&2
  exit 1
fi

url="https://apis.roblox.com/universes/v1/${SL_UNIVERSE_ID}/places/${SL_PLACE_ID}/versions?versionType=Published"
echo "Publishing $file to universe $SL_UNIVERSE_ID, place $SL_PLACE_ID..."

for attempt in 1 2 3; do
  body="$(mktemp)"
  code="$(curl -sS --max-time 120 --request POST "$url" \
    --header "x-api-key: ${ROBLOX_API_KEY}" \
    --header "Content-Type: application/octet-stream" \
    --data-binary "@${file}" \
    --output "$body" --write-out '%{http_code}')" || code="000"
  resp="$(cat "$body")"
  rm -f "$body"
  case "$code" in
    2??) echo "Published: $resp"; exit 0;;
    000|409|429|5??)
      echo "Attempt $attempt failed (HTTP $code): $resp" >&2
      [ "$attempt" -lt 3 ] && sleep $((attempt * 10))
      ;;
    *) echo "::error::Roblox rejected the publish (HTTP $code): $resp" >&2; exit 1;;
  esac
done
echo "::error::Publish failed after 3 attempts" >&2
exit 1
