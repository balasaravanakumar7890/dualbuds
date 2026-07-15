#!/usr/bin/env bash

set -e

echo "========================================="
echo " Dual Bluetooth Audio Installer"
echo "========================================="

# Check required commands
for cmd in pactl wpctl; do
  if ! command -v "$cmd" >/dev/null; then
    echo "Error: '$cmd' is not installed."
    exit 1
  fi
done

INSTALL_DIR="$HOME/.local/bin"
SCRIPT="$INSTALL_DIR/dualbuds"

mkdir -p "$INSTALL_DIR"

cat >"$SCRIPT" <<'EOF'
#!/usr/bin/env bash

set -e

# Remove previous combined sink
pactl unload-module module-combine-sink >/dev/null 2>&1 || true

# Detect Bluetooth sinks
mapfile -t BT_SINKS < <(
    pactl list short sinks | awk '/bluez_output/ {print $2}'
)

if [ "${#BT_SINKS[@]}" -ne 2 ]; then
    echo "Exactly two Bluetooth audio devices must be connected."
    exit 1
fi

echo "Using:"
echo " 1) ${BT_SINKS[0]}"
echo " 2) ${BT_SINKS[1]}"

# Create virtual sink
pactl load-module module-combine-sink \
    sink_name=combined \
    slaves="${BT_SINKS[0]},${BT_SINKS[1]}" >/dev/null

sleep 1

# Move all current streams
pactl list short sink-inputs | while read -r id rest; do
    pactl move-sink-input "$id" combined
done

# Unmute outputs
for sink in "${BT_SINKS[@]}"; do
    wpctl set-mute "$sink" 0 >/dev/null 2>&1 || true
done

echo
echo "Dual Bluetooth audio enabled."
EOF

chmod +x "$SCRIPT"

# Add ~/.local/bin to PATH if missing
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then

  SHELL_RC=""

  case "$SHELL" in
  */bash)
    SHELL_RC="$HOME/.bashrc"
    ;;
  */zsh)
    SHELL_RC="$HOME/.zshrc"
    ;;
  esac

  if [[ -n "$SHELL_RC" ]]; then
    if ! grep -q 'HOME/.local/bin' "$SHELL_RC" 2>/dev/null; then
      {
        echo
        echo '# Added by Dual Bluetooth Audio'
        echo 'export PATH="$HOME/.local/bin:$PATH"'
      } >>"$SHELL_RC"
    fi
  fi
fi

echo
echo "Installation completed."
echo
echo "Open a new terminal or run:"
echo
echo "source ~/.bashrc"
echo
echo "or"
echo
echo "source ~/.zshrc"
echo
echo "Then simply run:"
echo
echo "dualbuds"
