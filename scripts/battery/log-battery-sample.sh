#!/usr/bin/env bash

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SNAPSHOT_SCRIPT="$SCRIPT_DIR/battery-snapshot.sh"

LOG_DIR="$SCRIPT_DIR/../../data/private/battery"
LOG_FILE="$LOG_DIR/battery-samples.jsonl"
LOCK_FILE="$LOG_DIR/battery-log.lock"

if [[ ! -x "$SNAPSHOT_SCRIPT" ]]; then
    echo "ERROR: Snapshot script is missing or not executable: $SNAPSHOT_SCRIPT" >&2
    exit 1
fi

if ! command -v flock >/dev/null 2>&1; then
  echo "ERROR: Required command 'flock' was not found." >&2
  exit 1
fi

if ! mkdir -p "$LOG_DIR"; then
  echo "ERROR: Could not create telemetry directory: $LOG_DIR" >&2
  exit 1
fi

if ! exec 9>"$LOCK_FILE"; then
  echo "ERROR: Could not open lock file: $LOCK_FILE" >&2
  exit 1
fi

if ! flock -n 9; then
  echo "INFO: Another battery logger instance is already running; skipping sample." >&2
  exit 0
fi

if ! snapshot="$("$SNAPSHOT_SCRIPT")"; then
  echo "ERROR: Battery snapshot collection failed." >&2
  exit 1
fi

get_field() {
    local key="$1"

    printf '%s\n' "$snapshot" |
        awk -F= -v key="$key" '
          $1 == key {
            sub(/^[^=]*=/, "")
            print
            exit
          }
        '
}

require_field() {
  local name="$1"
  local value="$2"

  if [[ -z "$value" || "$value" == "unknown" ]]; then
    echo "ERROR: Required telemetry field is missing or invalid: $name" >&2
    return 1
  fi
}

timestamp="$(get_field TIMESTAMP)"
boot_id="$(get_field BOOT_ID)"
uptime_seconds="$(get_field UPTIME_SECONDS)"
battery_state="$(get_field BATTERY_STATE)"
ac_connected="$(get_field AC_CONNECTED)"
battery_percent="$(get_field BATTERY_PERCENT)"
energy_remaining="$(get_field ENERGY_REMAINING_WH)"
energy_full="$(get_field ENERGY_FULL_WH)"
energy_full_design="$(get_field ENERGY_FULL_DESIGN_WH)"
power_draw="$(get_field POWER_DRAW_W)"
voltage="$(get_field VOLTAGE_V)"
brightness="$(get_field BRIGHTNESS_PERCENT)"
power_profile="$(get_field POWER_PROFILE)"

if ! require_field "TIMESTAMP" "$timestamp" ||
  ! require_field "BOOT_ID" "$boot_id" ||
  ! require_field "UPTIME_SECONDS" "$uptime_seconds" ||
  ! require_field "BATTERY_STATE" "$battery_state" ||
  ! require_field "BATTERY_PERCENT" "$battery_percent" ||
  ! require_field "AC_CONNECTED" "$ac_connected"; then
  exit 1
fi

if [[ ! "$uptime_seconds" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
  echo "ERROR: UPTIME_SECONDS is not a valid number: $uptime_seconds" >&2
  exit 1
fi

if [[ ! "$battery_percent" =~ ^[0-9]+$ ]] ||
  (( battery_percent < 0 || battery_percent > 100 )); then
  echo "ERROR: BATTERY_PERCENT must be an integer from 0 to 100: $battery_percent" >&2
  exit 1
fi

if [[ "$ac_connected" != "0" && "$ac_connected" != "1" ]]; then
  echo "ERROR: AC_CONNECTED must be 0 or 1: $ac_connected" >&2
  exit 1
fi

if ! TIMESTAMP="$timestamp" \
BOOT_ID="$boot_id" \
UPTIME_SECONDS="$uptime_seconds" \
BATTERY_STATE="$battery_state" \
AC_CONNECTED="$ac_connected" \
BATTERY_PERCENT="$battery_percent" \
ENERGY_REMAINING="$energy_remaining" \
ENERGY_FULL="$energy_full" \
ENERGY_FULL_DESIGN="$energy_full_design" \
POWER_DRAW="$power_draw" \
VOLTAGE="$voltage" \
BRIGHTNESS="$brightness" \
POWER_PROFILE="$power_profile" \
python3 - "$LOG_FILE" <<'PY'
import json
import os
import sys


def number_or_none(name: str):
  value = os.environ.get(name, "")

  try:
    return float(value)
  except (TypeError, ValueError):
    return None


def integer_or_none(name: str):
  value = os.environ.get(name, "")

  try:
    return int(value)
  except (TypeError, ValueError):
    return None


def boolean_or_none(name: str):
  value = os.environ.get(name, "")

  if value == "1":
    return True

  if value == "0":
    return False

  return None


log_file = sys.argv[1]

sample = {
  "timestamp": os.environ.get("TIMESTAMP"),
  "system": {
    "bootId": os.environ.get("BOOT_ID"),
    "uptimeSeconds": number_or_none("UPTIME_SECONDS"),
  },
  "battery": {
    "state": os.environ.get("BATTERY_STATE"),
    "percent": integer_or_none("BATTERY_PERCENT"),
    "energyRemainingWh": number_or_none("ENERGY_REMAINING"),
    "energyFullWh": number_or_none("ENERGY_FULL"),
    "energyFullDesignWh": number_or_none("ENERGY_FULL_DESIGN"),
    "powerDrawW": number_or_none("POWER_DRAW"),
    "voltageV": number_or_none("VOLTAGE"),
  },
  "display": {
    "brightnessPercent": number_or_none("BRIGHTNESS"),
  },
  "power": {
    "acConnected": boolean_or_none("AC_CONNECTED"),
    "profile": os.environ.get("POWER_PROFILE"),
  },
}

with open(log_file, "a", encoding="utf-8") as file:
  file.write(json.dumps(sample, separators=(",", ":")))
  file.write("\n")
PY
then
  echo "ERROR: Failed to serialize or write battery sample." >&2
  exit 1
fi

echo "Battery sample recorded: $LOG_FILE"
