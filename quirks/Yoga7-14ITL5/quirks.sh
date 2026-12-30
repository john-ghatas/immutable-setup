#!/bin/bash
# Installation script for Lenovo Yoga 14ITL5 Touchpad Fix
SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
cd "$SCRIPT_DIR"

SERVICE_FILE="touchpad-resume-fix.service"
POLKIT_FILE="10-touchpad-reset.rules"
POLKIT_DEST="/etc/polkit-1/rules.d"

# Verify source files
for file in "$SERVICE_FILE" "$POLKIT_FILE"; do
    if [ ! -f "$file" ]; then
        echo "Error: Source file $file not found."
        exit 1
    fi
done

echo "Starting touchpad configuration installation..."

# Install SystemD unit
sudo cp "$SERVICE_FILE" /etc/systemd/system/
sudo mkdir -p /etc/systemd/system/touchpad-resume-fix.service.d
printf '[Service]\nExecStartPre=/usr/bin/sleep 3\n' | sudo tee /etc/systemd/system/touchpad-resume-fix.service.d/delay.conf
sudo systemctl daemon-reload
sudo systemctl enable --now "$SERVICE_FILE"

# Install Polkit rules
if [ ! -d "$POLKIT_DEST" ]; then
    sudo mkdir -p "$POLKIT_DEST"
fi

sudo cp "$POLKIT_FILE" "$POLKIT_DEST/"

echo "Installation complete. System configured successfully."

echo "Installing PPD and adding kargs parameters"
sudo systemctl enable --now powertop
rpm-ostree override remove tuned tuned-ppd --install power-profiles-daemon

rpm-ostree kargs \
  --append-if-missing='mem_sleep_default=deep' \
  --append-if-missing='i915.force_probe=!9a49' \
  --append-if-missing='xe.force_probe=9a49' \
  --append-if-missing='pcie_aspm=force'

echo "Adding touchpad watch unit"

# Watcher: starts touchpad-resume-fix when the touchpad falls back to mouse mode
sudo tee /usr/local/sbin/touchpad-watch >/dev/null <<'EOF'
#!/bin/bash
NAME="ELAN06FA:00 04F3:3138 Mouse"

find_mouse() {
  for n in /sys/class/input/event*/device/name; do
    if [ "$(cat "$n" 2>/dev/null)" = "$NAME" ]; then
      e=${n%/device/name}
      echo "/dev/input/${e##*/}"
      return
    fi
  done
}

while true; do
  node=$(find_mouse)
  [ -c "$node" ] || { sleep 2; continue; }

  # Waits here until the touchpad sends basic mouse events
  if [ "$(head -c 24 "$node" 2>/dev/null | wc -c)" -eq 24 ]; then
    echo "Fell back to mouse mode, running touchpad-resume-fix"
    systemctl start touchpad-resume-fix.service
    sleep 2
  else
    sleep 1
  fi
done
EOF
sudo chmod 755 /usr/local/sbin/touchpad-watch

sudo tee /etc/systemd/system/touchpad-watch.service >/dev/null <<'EOF'
[Unit]
Description=Restore touchpad multitouch when it falls back to mouse mode

[Service]
ExecStart=/usr/local/sbin/touchpad-watch
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now touchpad-watch.service
