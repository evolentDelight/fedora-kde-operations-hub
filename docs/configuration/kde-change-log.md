# KDE Plasma Customization Change Log

## Purpose

This document records deliberate changes made to the Fedora KDE Plasma workspace.

Each change should improve usability, organization, productivity, observability, or personal enjoyment. Changes should be introduced gradually and verified before additional customization is performed.

## Documentation standard

Every meaningful change should record:

1. The date
2. The component changed
3. The previous state
4. The new state
5. The reason for the change
6. How the change was applied
7. How the result was verified
8. How to reverse the change
9. Any problems encountered
10. Whether screenshots contain private information

---

## Change entry template

### Change: Short descriptive title

* **Date:** YYYY-MM-DD
* **Component:** Panel, launcher, system tray, virtual desktops, shortcuts, KRunner, Konsole, Dolphin, Kate, widgets, power settings, display settings, or another KDE component
* **Status:** Planned, completed, reverted, or needs review

#### Previous state

Describe the configuration before the change.

#### New state

Describe the resulting configuration.

#### Reason

Explain the usability, organizational, technical, or personal reason for making the change.

#### Procedure

Document the menu path, command, or configuration method used.

```text
System Settings → Category → Setting
```

#### Verification

Explain how the result was tested.

#### Reversal procedure

Explain how to restore the previous configuration.

#### Problems and troubleshooting

Record unexpected behavior, error messages, and the evidence used to investigate them.

#### Privacy notes

Record whether screenshots or configuration exports contain:

* Usernames
* Hostnames
* Wi-Fi names
* Notifications
* Email addresses
* Personal filenames
* Calendar information
* Device names
* Application-account details

#### GitHub notes

State whether the change is appropriate for the public repository and whether any associated screenshot or configuration file must be sanitized.

---

## Customization principles

* Introduce one meaningful change at a time.
* Avoid installing many themes, widgets, or extensions simultaneously.
* Prefer built-in KDE functionality before adding third-party components.
* Verify downloaded themes and widgets before installation.
* Do not commit secrets or private workstation data.
* Keep changes reversible whenever practical.
* Investigate problems before resetting or deleting configuration files.
* Record why a setting is useful rather than documenting only where it is located.
