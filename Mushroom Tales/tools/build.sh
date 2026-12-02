#!/usr/bin/env bash
set -euo pipefail

DEVICE="${1:-fr165}"
MODE="${2:-}"
KEY="${GARMIN_DEV_KEY:-$HOME/.Garmin/ConnectIQ/developer_key.der}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
JUNGLE="$ROOT/monkey.jungle"
BIN="$ROOT/bin"
mkdir -p "$BIN"

if [[ ! -f "$KEY" ]]; then
  echo "Signing key not found: $KEY" >&2
  exit 1
fi

case "$MODE" in
  --export)
    monkeyc -e -f "$JUNGLE" -o "$BIN/MushroomTales-v1.0.0.iq" -y "$KEY" -r
    echo "Exported $BIN/MushroomTales-v1.0.0.iq"
    ;;
  --test)
    monkeyc -d "$DEVICE" -f "$JUNGLE" -o "$BIN/MushroomTales-test.prg" -y "$KEY" --unit-test
    echo "Built $BIN/MushroomTales-test.prg"
    echo "Start the simulator, then run: monkeydo $BIN/MushroomTales-test.prg $DEVICE /t"
    ;;
  --all)
    while IFS= read -r d; do
      [[ -z "$d" ]] && continue
      monkeyc -d "$d" -f "$JUNGLE" -o "$BIN/MushroomTales-$d.prg" -y "$KEY" -w
      echo "OK $d"
    done < <(grep -o 'iq:product id="[^"]*"' "$ROOT/manifest.xml" | sed 's/.*id="//;s/"//')
    ;;
  *)
    monkeyc -d "$DEVICE" -f "$JUNGLE" -o "$BIN/MushroomTales-$DEVICE.prg" -y "$KEY" -w
    echo "Built $BIN/MushroomTales-$DEVICE.prg"
    ;;
esac
