#!/usr/bin/env python3

import json
from datetime import datetime
from pathlib import Path


LOG_FILE = Path("data/private/battery/battery-samples.jsonl")


def load_samples():
    samples = []

    with LOG_FILE.open("r", encoding="utf-8") as file:
        for line_number, line in enumerate(file, start=1):
            line = line.strip()

            if not line:
                continue

            try:
                sample = json.loads(line)
            except json.JSONDecodeError as error:
                print(
                    f"WARNING: Skipping invalid JSON on line {line_number}: {error}"
                )
                continue

            samples.append(sample)

    return samples


def find_discharge_sessions(samples):
    sessions = []
    session_start = None

    for previous, current in zip(samples, samples[1:]):
        previous_ac = previous.get("power", {}).get("acConnected")
        current_ac = current.get("power", {}).get("acConnected")

        previous_boot_id = previous.get("system", {}).get("bootId")
        current_boot_id = current.get("system", {}).get("bootId")

        if previous_ac is None or current_ac is None:
            session_start = None
            continue

        previous_time = datetime.fromisoformat(previous["timestamp"])
        current_time = datetime.fromisoformat(current["timestamp"])

        gap_seconds = (current_time - previous_time).total_seconds()

        if (
            previous_boot_id is not None
            and current_boot_id is not None
            and previous_boot_id != current_boot_id
        ):
            session_start = None
            continue

        if gap_seconds > 300:
            session_start = None
            continue

        if previous_ac is True and current_ac is False:
            session_start = current

        elif (
            previous_ac is False
            and current_ac is True
            and session_start is not None
        ):
            sessions.append(
                {
                    "start": session_start,
                    "end": current,
                }
            )

            session_start = None

    return sessions


samples = load_samples()
sessions = find_discharge_sessions(samples)

print(f"Samples loaded: {len(samples)}")
print(f"Completed discharge sessions found: {len(sessions)}")

for index, session in enumerate(sessions, start=1):
    start = session["start"]
    end = session["end"]

    start_time = datetime.fromisoformat(start["timestamp"])
    end_time = datetime.fromisoformat(end["timestamp"])

    duration_seconds = (end_time - start_time).total_seconds()

    start_energy = start.get("battery", {}).get("energyRemainingWh")
    end_energy = end.get("battery", {}).get("energyRemainingWh")

    energy_consumed = None
    average_power = None

    if start_energy is not None and end_energy is not None:
        energy_consumed = start_energy - end_energy

        if duration_seconds > 0:
            duration_hours = duration_seconds / 3600
            average_power = energy_consumed / duration_hours

    print()
    print(f"Session {index}")
    print(f"  Observed start: {start['timestamp']}")
    print(f"  Observed end:   {end['timestamp']}")
    print(
        f"  Battery:        "
        f"{start['battery']['percent']}% "
        f"→ {end['battery']['percent']}%"
    )
    if start_energy is not None and end_energy is not None:
        print(
            f"  Energy:         "
            f"{start_energy} Wh → {end_energy} Wh"
        )
    else:
        print("  Energy:         unavailable")

    print(f"  Duration:       {duration_seconds:.0f} seconds")

    if energy_consumed is not None:
        print(f"  Energy used:    {energy_consumed:.2f} Wh")
    else:
        print("  Energy used:    unavailable")

    if average_power is not None:
        print(f"  Average power:  {average_power:.2f} W")
    else:
        print("  Average power:  unavailable")
