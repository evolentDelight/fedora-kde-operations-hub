#!/usr/bin/env bash

set -u

AC_PATH="/sys/class/power_supply/ADP0"
BATTERY_PATH="/sys/class/power_supply/BAT0"
BOOT_ID_PATH="/proc/sys/kernel/random/boot_id"
UPTIME_PATH="/proc/uptime"

read_value() {
  local file="$1"

  if [[ -r "$file" ]]; then
    cat "$file"
  else
    printf 'unknown\n'
  fi
}

micro_to_unit() {
  local value="$1"

  if [[ "$value" =~ ^[0-9]+$ ]]; then
    awk -v value="$value" 'BEGIN { printf "%.3f", value / 1000000 }'
  else
    printf 'unknown'
  fi
}

get_brightness_percent() {
  local backlight
  backlight="$(find /sys/class/backlight -mindepth 1 -maxdepth 1 -type l 2>/dev/null | head -n 1)"

  if [[ -z "$backlight" ]]; then
    printf 'unknown'
    return
  fi

  local current max

  current="$(read_value "$backlight/brightness")"
  max="$(read_value "$backlight/max_brightness")"

  if [[ "$current" =~ ^[0-9]+$ && "$max" =~ ^[0-9]+$ && "$max" -gt 0 ]]; then
    awk -v current="$current" -v max="$max" 'BEGIN {printf "%.1f", (current / max) * 100 }'
  else
    printf 'unknown'
  fi
}

get_power_profile() {
  if command -v tuned-adm >/dev/null 2>&1; then
    tuned-adm active 2>/dev/null |
      sed -n 's/^Current active profile:[[:space:]]*//p'
  else
    printf 'unknown'
  fi
}

if [[ ! -d "$BATTERY_PATH" ]]; then
  echo "ERROR: Battery device BAT0 was not found." >&2
  exit 1
fi

timestamp="$(date --iso-8601=seconds)"
state="$(read_value "$BATTERY_PATH/status")"
percentage="$(read_value "$BATTERY_PATH/capacity")"
ac_online="$(read_value "$AC_PATH/online")"

energy_now="$(read_value "$BATTERY_PATH/energy_now")"
energy_full="$(read_value "$BATTERY_PATH/energy_full")"
energy_full_design="$(read_value "$BATTERY_PATH/energy_full_design")"
power_now="$(read_value "$BATTERY_PATH/power_now")"
voltage_now="$(read_value "$BATTERY_PATH/voltage_now")"

brightness_percent="$(get_brightness_percent)"
power_profile="$(get_power_profile)"

boot_id="$(read_value "$BOOT_ID_PATH")"
if [[ -r "$UPTIME_PATH" ]]; then
  uptime_seconds="$(awk '{print $1}' "$UPTIME_PATH")"
else
  uptime_seconds="unknown"
fi

echo "TIMESTAMP=$timestamp"
printf 'BOOT_ID=%s\n' "$boot_id"
printf 'UPTIME_SECONDS=%s\n' "$uptime_seconds"
echo "BATTERY_STATE=$state"
echo "AC_CONNECTED=$ac_online"
echo "BATTERY_PERCENT=$percentage"
echo "ENERGY_REMAINING_WH=$(micro_to_unit "$energy_now")"
echo "ENERGY_FULL_WH=$(micro_to_unit "$energy_full")"
echo "ENERGY_FULL_DESIGN_WH=$(micro_to_unit "$energy_full_design")"
echo "POWER_DRAW_W=$(micro_to_unit "$power_now")"
echo "VOLTAGE_V=$(micro_to_unit "$voltage_now")"
echo "BRIGHTNESS_PERCENT=$brightness_percent"
echo "POWER_PROFILE=$power_profile"
