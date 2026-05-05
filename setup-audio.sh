#!/usr/bin/env bash
# ubuntu-vmware-audio-fix: setup-audio.sh
# Run once after a fresh Ubuntu install on a VMware VM to configure PulseAudio.
# Usage: bash setup-audio.sh
set -euo pipefail

echo "[audio-setup] Installing PulseAudio..."
apt install -y pulseaudio

echo "[audio-setup] Masking PipeWire..."
systemctl --user stop    pipewire.socket pipewire.service 2>/dev/null || true
systemctl --user disable pipewire.socket pipewire.service 2>/dev/null || true
systemctl --user mask    pipewire pipewire.socket         2>/dev/null || true

echo "[audio-setup] Removing any no-audio WirePlumber override..."
rm -f "$HOME/.config/wireplumber/wireplumber.conf.d/99-no-audio.conf"

echo "[audio-setup] Enabling PulseAudio..."
systemctl --user unmask  pulseaudio pulseaudio.socket
systemctl --user enable  pulseaudio.service
systemctl --user restart pulseaudio.service

echo "[audio-setup] Done. Audio is configured."
