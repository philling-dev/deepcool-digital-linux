# 🌡️ DeepCool Digital for Linux

<div align="center">

![License](https://img.shields.io/badge/license-GPL--3.0-blue.svg)
![Platform](https://img.shields.io/badge/platform-Linux-green.svg)
![Distro](https://img.shields.io/badge/distro-Ubuntu%20%7C%20Debian%20%7C%20Mint-orange.svg)
![Version](https://img.shields.io/badge/version-2.0.0-brightgreen.svg)
![GitHub stars](https://img.shields.io/github/stars/philling-dev/deepcool-digital-linux?style=social)

**The DeepCool Digital experience on Linux: a ready-to-install package with a tray app**  
*Real-time CPU temperature and usage on your cooler's built-in display*

[📥 **Install**](#-installation) • [🖱️ **Tray app**](#️-tray-app) • [🐛 **Issues**](../../issues) • [💖 **Support**](#-support-development)

</div>

---

This project packages the excellent [**deepcool-digital-linux**](https://github.com/Nortank12/deepcool-digital-linux) driver by **Nortank12** for Debian/Ubuntu and adds what the Windows software has and the command line doesn't: a **system tray app** to change the display settings with a click.

## ⭐ Features

🖥️ **Display driver** (by [Nortank12](https://github.com/Nortank12/deepcool-digital-linux))
- CPU temperature, CPU usage and automatic switching (plus power, frequency and GPU data on devices that support it)
- Celsius or Fahrenheit
- High temperature alarm
- Adjustable refresh interval

🖱️ **Tray app** (this project)
- Change display mode, temperature unit, alarm and refresh interval from the panel
- Optional CPU temperature next to the icon
- Shows only the options your device supports
- No password prompts for the logged-in user (polkit)
- English and Portuguese

📦 **Packaging** (this project)
- One `.deb` with everything: driver, systemd service, udev rule, tray app
- Starts on boot, survives updates, removes cleanly

## 🖥️ Compatibility

**Systems:** Ubuntu 22.04+, Debian 12+, Linux Mint 21+, Pop!_OS and other Debian-based distributions (x86_64).

**Devices:** every device supported by the upstream driver — AK, AG, LS, LD, LP, LQ and CH series, including PRO, SE and G2 NYX variants. See the [upstream device list](https://github.com/Nortank12/deepcool-digital-linux/tree/main/device-list).

Tested on Ubuntu 26.04 LTS with an **AK500S DIGITAL**.

## 📥 Installation

```bash
wget https://github.com/philling-dev/deepcool-digital-linux/releases/latest/download/deepcool-digital_2.0.0_amd64.deb
sudo apt install ./deepcool-digital_2.0.0_amd64.deb
```

That's it: the display starts working right away and on every boot. Open **DeepCool Digital** from the app menu to show the tray icon (it starts automatically on the next login).

Or with the install script:

```bash
curl -fsSL https://raw.githubusercontent.com/philling-dev/deepcool-digital-linux/main/install.sh | bash
```

> **Upgrading from 1.x:** just install the new package. It replaces `deepcool-ak500s-digital` automatically. Note that the display modes are now called `cpu_temp` / `cpu_usage` / `auto`.

## 🖱️ Tray app

Click the icon in the top/bottom panel:

| Menu | What it does |
|------|--------------|
| **Display** | What the cooler shows: automatic, CPU temperature, CPU usage... |
| **Temperature unit** | °C or °F |
| **Refresh interval** | 0.5 s, 1 s or 2 s |
| **High temperature alarm** | Flashes the display above the device limit |
| **Show CPU temperature in the panel** | Text next to the icon |
| **Restart driver** | Restarts the service |

> **GNOME users:** the tray needs the *AppIndicator* extension. It is enabled by default on Ubuntu; on other distributions install `gnome-shell-extension-appindicator`.

## ⌨️ Command line

The settings live in `/etc/default/deepcool-digital`:

```bash
DEEPCOOL_ARGS="--mode auto --alarm"
```

Edit it and run `sudo systemctl restart deepcool-digital`. Main options:

| Option | Description |
|--------|-------------|
| `-m, --mode <MODE>` | Display mode (`auto`, `cpu_temp`, `cpu_usage`, ... depending on the device) |
| `-s, --secondary <MODE>` | Secondary display mode (CH/LP series) |
| `-u, --update <MS>` | Refresh interval, 100–2000 ms (default 1000) |
| `-f, --fahrenheit` | Use °F |
| `-a, --alarm` | Enable the alarm |
| `-l, --list` | List connected devices |

Run `deepcool-digital-linux --help` for all options. Useful commands:

```bash
systemctl status deepcool-digital        # service status
journalctl -u deepcool-digital -f        # live logs
deepcool-digital-linux --list            # detected devices
```

## 🔧 Troubleshooting

<details>
<summary><b>Device not detected</b></summary>

```bash
lsusb | grep -i deepcool                 # is it connected? (vendor 3633)
deepcool-digital-linux --list
sudo udevadm control --reload-rules && sudo udevadm trigger
```
Make sure the cooler's USB cable is connected to an internal USB 2.0 header.
</details>

<details>
<summary><b>No tray icon</b></summary>

- Open **DeepCool Digital** from the app menu.
- On GNOME, enable the AppIndicator extension (`gnome-shell-extension-appindicator`).
- Run `deepcool-digital-tray` in a terminal to see errors.
</details>

<details>
<summary><b>Service won't start</b></summary>

```bash
journalctl -u deepcool-digital -n 50
cat /etc/default/deepcool-digital        # check the options
```
</details>

## 🗑️ Uninstallation

```bash
sudo apt remove deepcool-digital         # keep settings
sudo apt purge deepcool-digital          # also remove settings
```

## 🛠️ Building the package

```bash
git clone https://github.com/philling-dev/deepcool-digital-linux.git
cd deepcool-digital-linux
packaging/build-deb.sh                   # output in dist/
```

The script downloads the pinned upstream driver release and verifies its SHA-256.

## 📁 Repository layout

```
gui/deepcool-digital-tray     tray app (Python, GTK 3, AyatanaAppIndicator)
packaging/build-deb.sh        builds the .deb
packaging/files/              systemd service, udev rule, polkit policy, icons...
install.sh                    downloads and installs the latest release
```

## 💖 Support Development

If this project has been helpful to you, please consider supporting it!

### ☕ Buy me a coffee
- **[coff.ee/philling](https://coff.ee/philling)**

### 🪙 Bitcoin
```
1Lyy8GJignLbTUoTkR1HKSe8VTkzAvBMLm
```

Please also consider supporting [Nortank12](https://github.com/Nortank12/deepcool-digital-linux), the author of the driver.

## 🤝 Contributing

Contributions are welcome! See the [Contributing Guide](CONTRIBUTING.md). Driver issues (new devices, wrong readings) belong in the [upstream repository](https://github.com/Nortank12/deepcool-digital-linux/issues).

## 📄 License

[GPL-3.0](LICENSE). The bundled driver is [deepcool-digital-linux](https://github.com/Nortank12/deepcool-digital-linux) by Nortank12, distributed unmodified under GPL-3.0; its source code is available in the upstream repository at the tag used by each release.

## 🙏 Acknowledgments

- **[Nortank12/deepcool-digital-linux](https://github.com/Nortank12/deepcool-digital-linux)** — the driver and the device protocol work
- **DeepCool** for the hardware
- Everyone who tested and reported devices

---

<div align="center">

**⭐ If this project helped you, please give it a star! ⭐**

</div>

**Keywords:** `linux`, `deepcool`, `cpu cooler`, `driver`, `temperature`, `monitoring`, `digital display`, `tray`, `ak500s`, `ak400`, `ak620`, `ag400`, `ag620`, `ld240`, `ld360`, `ubuntu`, `debian`
