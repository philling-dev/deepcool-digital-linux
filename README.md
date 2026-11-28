# DeepCool Digital for Linux

[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/philling-dev/deepcool-digital-linux)](https://github.com/philling-dev/deepcool-digital-linux/releases/latest)
![Platform](https://img.shields.io/badge/platform-Linux%20x86__64-lightgrey.svg)

Display driver and system tray app for DeepCool Digital CPU coolers and AIOs on Debian-based Linux distributions.

This project packages the [deepcool-digital-linux](https://github.com/Nortank12/deepcool-digital-linux) driver by Nortank12 as a ready-to-install `.deb` and adds a tray application that provides the configuration options of the official DeepCool Digital software for Windows.

## Contents

- [Features](#features)
- [Compatibility](#compatibility)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Uninstallation](#uninstallation)
- [Building from source](#building-from-source)
- [Contributing](#contributing)
- [License](#license)

## Features

**Display driver**
- Real-time CPU temperature and usage on the cooler display, with automatic switching
- Power, frequency and GPU data on devices that support them
- Celsius or Fahrenheit
- High temperature alarm
- Configurable refresh interval (100–2000 ms)

**Tray application**
- Change display mode, temperature unit, alarm and refresh interval from the panel
- Optional CPU temperature indicator next to the icon
- Shows only the options supported by the connected device
- No password prompt for the active user (polkit)
- English and Portuguese interface

**Packaging**
- Single `.deb` containing the driver, systemd service, udev rule and tray application
- Service enabled on install and started at boot
- Clean upgrade and removal through `apt`

## Compatibility

| | |
|---|---|
| **Distributions** | Ubuntu 22.04+, Debian 12+, Linux Mint 21+, Pop!_OS and other Debian-based distributions |
| **Architecture** | x86_64 |
| **Devices** | AK, AG, LS, LD, LP, LQ and CH series, including PRO, SE and G2 NYX variants — see the [upstream device list](https://github.com/Nortank12/deepcool-digital-linux/tree/main/device-list) |
| **Tested on** | Ubuntu 26.04 LTS with an AK500S DIGITAL |

## Installation

Download and install the latest release:

```bash
wget https://github.com/philling-dev/deepcool-digital-linux/releases/latest/download/deepcool-digital_2.0.0_amd64.deb
sudo apt install ./deepcool-digital_2.0.0_amd64.deb
```

Alternatively, use the install script, which downloads the latest release automatically:

```bash
curl -fsSL https://raw.githubusercontent.com/philling-dev/deepcool-digital-linux/main/install.sh | bash
```

The display starts working immediately. Launch **DeepCool Digital** from the application menu to show the tray icon; it starts automatically on subsequent logins.

> **Upgrading from 1.x:** install the new package directly; it replaces `deepcool-ak500s-digital`. Display modes were renamed to `auto`, `cpu_temp` and `cpu_usage`.

## Usage

### Tray application

| Menu item | Description |
|-----------|-------------|
| Display | Data shown on the cooler (automatic, CPU temperature, CPU usage, etc.) |
| Temperature unit | °C or °F |
| Refresh interval | 0.5 s, 1 s or 2 s |
| High temperature alarm | Flashes the display above the device limit |
| Show CPU temperature in the panel | Text indicator next to the icon |
| Restart driver | Restarts the display service |

On GNOME, the tray icon requires the AppIndicator extension. It is enabled by default on Ubuntu; on other distributions install `gnome-shell-extension-appindicator`.

### Service

```bash
systemctl status deepcool-digital      # service status
journalctl -u deepcool-digital -f      # live logs
deepcool-digital-linux --list          # connected devices
```

## Configuration

Service options are stored in `/etc/default/deepcool-digital`:

```bash
DEEPCOOL_ARGS="--mode auto --alarm"
```

After editing the file manually, run `sudo systemctl restart deepcool-digital`.

| Option | Description |
|--------|-------------|
| `-m, --mode <MODE>` | Display mode (`auto`, `cpu_temp`, `cpu_usage`, … depending on the device) |
| `-s, --secondary <MODE>` | Secondary display mode (CH and LP series) |
| `-u, --update <MS>` | Refresh interval in milliseconds, 100–2000 (default: 1000) |
| `-f, --fahrenheit` | Display temperature in °F |
| `-a, --alarm` | Enable the high temperature alarm |
| `-l, --list` | List connected devices |

See `deepcool-digital-linux --help` for the complete list.

## Troubleshooting

**Device not detected**

```bash
lsusb | grep -i deepcool               # vendor ID 3633
deepcool-digital-linux --list
sudo udevadm control --reload-rules && sudo udevadm trigger
```

Make sure the cooler's USB cable is connected to an internal USB 2.0 header.

**Tray icon not visible**

- Launch **DeepCool Digital** from the application menu.
- On GNOME, make sure the AppIndicator extension is enabled.
- Run `deepcool-digital-tray` in a terminal to see error messages.

**Service fails to start**

```bash
journalctl -u deepcool-digital -n 50
cat /etc/default/deepcool-digital
```

## Uninstallation

```bash
sudo apt remove deepcool-digital       # keep settings
sudo apt purge deepcool-digital        # remove settings as well
```

## Building from source

```bash
git clone https://github.com/philling-dev/deepcool-digital-linux.git
cd deepcool-digital-linux
packaging/build-deb.sh                 # output: dist/
```

The build script downloads the pinned upstream driver release and verifies its SHA-256 checksum.

### Repository layout

```
gui/deepcool-digital-tray     Tray application (Python, GTK 3, AyatanaAppIndicator)
packaging/build-deb.sh        Package build script
packaging/files/              systemd service, udev rule, polkit policy, icons
install.sh                    Installer for the latest release
```

## Contributing

Contributions are welcome. Please read the [contributing guide](CONTRIBUTING.md) before opening a pull request. Issues related to the driver itself — new devices or incorrect readings — should be reported to the [upstream repository](https://github.com/Nortank12/deepcool-digital-linux/issues).

## License

This project is licensed under the [GNU General Public License v3.0](LICENSE).

The bundled driver, [deepcool-digital-linux](https://github.com/Nortank12/deepcool-digital-linux) by Nortank12, is distributed unmodified under the GPL-3.0. Its source code is available in the upstream repository at the tag referenced by each release.

## Acknowledgments

- [Nortank12/deepcool-digital-linux](https://github.com/Nortank12/deepcool-digital-linux) for the driver and the device protocol research
