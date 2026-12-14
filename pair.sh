#!/usr/bin/env bash
# Pairs in one bluetoothctl session with an agent, so the link key is stored (Bonded: yes).
# The earbuds must be blinking (pairing mode) before running this.
set -euo pipefail

NAME=ITW

bluetoothctl --timeout 15 scan on >/dev/null
MAC=$(bluetoothctl devices | awk -v n="$NAME" '$0 ~ n {print $2; exit}')
if [[ -z "$MAC" ]]; then
  echo "No device named '$NAME' found. Are the earbuds blinking?" >&2
  exit 1
fi
echo "Found $MAC"

{
  echo "agent NoInputNoOutput"
  echo "default-agent"
  echo "pair $MAC"
  sleep 10
  echo "trust $MAC"
  echo "connect $MAC"
  sleep 8
  echo "quit"
} | bluetoothctl >/dev/null

bluetoothctl info "$MAC" | grep -E 'Name|Paired|Bonded|Trusted|Connected'
