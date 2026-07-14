# 🎧 Dual Bluetooth Audio for Linux (PipeWire)

Play the same audio simultaneously on **two Bluetooth earbuds/headphones** on Linux.

This project creates a virtual **combined audio sink** using PipeWire's PulseAudio compatibility layer and automatically routes all active audio streams to it.

Works with **any two connected Bluetooth audio devices**.

---

## Features

- ✅ Stream audio to two Bluetooth earbuds/headphones simultaneously.
- ✅ Works with Firefox, Spotify, VLC, Chrome, MPV, etc.
- ✅ Automatically detects connected Bluetooth audio devices.
- ✅ No need to manually configure Helvum every time.
- ✅ No hardcoded device names or MAC addresses.
- ✅ One command enables dual Bluetooth audio.

---

## Requirements

- Linux
- PipeWire
- WirePlumber
- Bluetooth working correctly
- `pactl`
- `wpctl`

Most modern Arch Linux installations already satisfy these requirements.

---

## How it Works

Normally Linux sends audio to **one output device**.

```
Firefox
    │
    ▼
Bluetooth Earbud A
```

This project creates a virtual sink.

```
             Firefox
                │
                ▼
        Combined Sink
          /       \
         ▼         ▼
 Earbud A      Earbud B
```

Every application sends audio to the virtual sink.

The virtual sink duplicates the audio stream to both Bluetooth devices.

---

## Installation

Create a directory for user scripts.

```bash
mkdir -p ~/.local/bin
```

Create the script.

```bash
nano ~/.local/bin/dualbuds
```

Paste the following script.

```bash
#!/usr/bin/env bash

set -e

# Remove previous combined sink
pactl unload-module module-combine-sink >/dev/null 2>&1 || true

# Find connected Bluetooth sinks
mapfile -t BT_SINKS < <(
    pactl list short sinks | awk '/bluez_output/ {print $2}'
)

if [ "${#BT_SINKS[@]}" -ne 2 ]; then
    echo "❌ Exactly two Bluetooth audio devices must be connected."
    exit 1
fi

echo "Using:"
echo " 1) ${BT_SINKS[0]}"
echo " 2) ${BT_SINKS[1]}"

# Create combined sink
pactl load-module module-combine-sink \
    sink_name=combined \
    slaves="${BT_SINKS[0]},${BT_SINKS[1]}" >/dev/null

sleep 1

# Move all active streams to combined sink
pactl list short sink-inputs | while read -r id rest; do
    pactl move-sink-input "$id" combined
done

# Unmute Bluetooth devices
for sink in "${BT_SINKS[@]}"; do
    wpctl set-mute "$sink" 0 2>/dev/null || true
done

echo "✅ Dual Bluetooth audio enabled!"
```

Make it executable.

```bash
chmod +x ~/.local/bin/dualbuds
```

---

## Optional Alias

Bash

```bash
echo 'alias dualbuds="$HOME/.local/bin/dualbuds"' >> ~/.bashrc
source ~/.bashrc
```

Zsh

```bash
echo 'alias dualbuds="$HOME/.local/bin/dualbuds"' >> ~/.zshrc
source ~/.zshrc
```

---

## Usage

1. Connect two Bluetooth earbuds/headphones.
2. Start playing audio.
3. Run

```bash
dualbuds
```

Done.

---

## Example

Works with combinations like:

- AirPods + Sony XM5
- Boat Airdopes + JBL
- AirPods Pro + Realme Buds
- Sony + Bose

No script changes required.

---

## Troubleshooting

### Only one headset plays

Verify both devices are connected.

```bash
pactl list short sinks
```

You should see two entries beginning with

```
bluez_output
```

---

### No audio

Restart PipeWire.

```bash
systemctl --user restart pipewire pipewire-pulse wireplumber
```

Reconnect both Bluetooth devices and run

```bash
dualbuds
```

again.

---

### More than two Bluetooth devices connected

Disconnect extras.

The script currently expects exactly **two** Bluetooth audio devices.

---

## How it was built

This project uses:

- PipeWire
- WirePlumber
- PulseAudio compatibility (`module-combine-sink`)
- `pactl`
- `wpctl`

The workflow is:

1. Detect connected Bluetooth sinks.
2. Remove any previous virtual sink.
3. Create a new combined sink.
4. Move all active application streams to it.
5. Unmute Bluetooth outputs.

---

## Future Improvements

- Automatic activation when two Bluetooth devices connect.
- WirePlumber integration.
- GUI launcher.
- KDE/GNOME extension.
- Support mirroring to any number of Bluetooth devices.

---

## License

MIT
