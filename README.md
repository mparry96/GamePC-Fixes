# GamePC-Fixes
Fixes to get my gaming PC fully working how I like it

**Bluetooth fix**  
curl -fsSL 'https://raw.githubusercontent.com/mparry96/GamePC-Fixes/main/Bazzite%20Fixes/bazzite-bluetooth-fix.sh' | sudo bash

**Gigabyte out the box sleep fix**  
ujust _toggle-gigabyte-wake-fix

**Run Alternate custom sleep fix  **
curl -fsSL 'https://raw.githubusercontent.com/mparry96/GamePC-Fixes/main/Bazzite%20Fixes/bazzite-sleep-fix.sh' | sudo bash


**Install Dash to dock extention**  
ujust toggle-dash-to-dock


**Gnome alt key behaviour**  
gsettings set org.gnome.desktop.wm.preferences mouse-button-modifier '<Alt>'  
gsettings set org.gnome.desktop.wm.preferences resize-with-right-button true
