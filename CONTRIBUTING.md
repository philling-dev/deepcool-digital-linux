# 🤝 Contributing Guide

Thank you for your interest in contributing to **DeepCool Digital for Linux**!

## Where does my issue belong?

| Problem | Where to report |
|---------|-----------------|
| New device support, wrong readings, display protocol | [Nortank12/deepcool-digital-linux](https://github.com/Nortank12/deepcool-digital-linux/issues) (the driver) |
| Tray app, `.deb` package, install script, service | [This repository](../../issues) |

When reporting, include your distribution, desktop environment, the output of `deepcool-digital-linux --list` and `journalctl -u deepcool-digital -n 50`.

## Development setup

```bash
git clone https://github.com/philling-dev/deepcool-digital-linux.git
cd deepcool-digital-linux

# Tray app dependencies
sudo apt install python3-gi gir1.2-gtk-3.0 gir1.2-ayatanaappindicator3-0.1

# Run the tray app from the source tree (needs the package installed for the driver/helper)
./gui/deepcool-digital-tray

# Build the package
packaging/build-deb.sh
sudo apt install ./dist/deepcool-digital_*_amd64.deb
```

## Guidelines

- Keep the tray app dependency-free beyond GTK 3 and AyatanaAppIndicator.
- The device capability table in `gui/deepcool-digital-tray` mirrors upstream `src/main.rs`; update it when bumping the driver version in `packaging/build-deb.sh`.
- Every option accepted by `packaging/files/apply-config` must be whitelisted there: it runs as root.
- Test install, upgrade and `apt purge` before opening a pull request.

## Pull requests

1. Fork the repository
2. Create a branch (`git checkout -b feature/my-feature`)
3. Commit your changes
4. Push and open a Pull Request describing what you tested

By contributing you agree that your contributions are licensed under the GPL-3.0.
