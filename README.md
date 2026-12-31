# GamePC-Fixes for Bazzite
Fixes to get my gaming PC fully working how I like it.

## Bluetooth fix

```bash
curl -fsSL 'https://raw.githubusercontent.com/mparry96/GamePC-Fixes/main/Bazzite%20Fixes/bazzite-bluetooth-fix.sh' | sudo bash
```

## Gigabyte out-of-the-box sleep fix

```bash
ujust _toggle-gigabyte-wake-fix
```

## Alternative custom sleep fix

```bash
curl -fsSL 'https://raw.githubusercontent.com/mparry96/GamePC-Fixes/main/Bazzite%20Fixes/bazzite-sleep-fix.sh' | sudo bash
```

> **Note:** Use only one of the two sleep fixes, not both.

## Install/enable Dash to Dock extension

```bash
ujust toggle-dash-to-dock
```

## GNOME Alt key behaviour

```bash
gsettings set org.gnome.desktop.wm.preferences mouse-button-modifier '<Alt>'
gsettings set org.gnome.desktop.wm.preferences resize-with-right-button true
```

## ProtonUp-QT
```bash
flatpak install flathub net.davidotek.pupgui2
```
