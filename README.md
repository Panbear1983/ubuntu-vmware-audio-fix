# ubuntu-vmware-audio-fix

A post-install script that fixes audio on Ubuntu running inside a VMware VM. Switches the audio stack from PipeWire to PulseAudio, which resolves no-sound and jitter issues common in VMware guests.

---

## The Problem

Fresh Ubuntu installs default to PipeWire as the audio server. On VMware VMs this causes:

- No sound at all despite the audio hardware being detected
- Jittery or crackling audio
- `pactl` refusing connections (`Connection refused`)
- WirePlumber silently disabling audio via override configs

---

## Before You Run This Script

**Check your VMware settings on the host machine first:**

1. Right-click the VM → **Settings** → **Sound Card**
2. Ensure **"Connected"** and **"Connect at power on"** are both ticked
3. Confirm the output device points to your physical speakers

If there is no Sound Card listed, click **Add → Sound Card** to add one. No amount of Linux-side configuration will produce sound if VMware isn't passing audio through to the host.

---

## Quick Start

Run once after a fresh Ubuntu install (inside the VM, as your normal user):

```bash
bash setup-audio.sh
```

---

## What It Does

| Step | Action |
|------|--------|
| 1 | Installs `pulseaudio` if not already present |
| 2 | Stops, disables, and masks `pipewire` and `pipewire.socket` |
| 3 | Removes `99-no-audio.conf` WirePlumber override if present |
| 4 | Unmasks, enables, and starts `pulseaudio.service` |

---

## Requirements

- Ubuntu 22.04 LTS or later
- VMware Workstation, Player, or Fusion
- Run as your normal user (not root) — the script uses `systemctl --user`

---

## Verify It Worked

```bash
pactl info           # should show: Server Name: pulseaudio
pactl list sinks     # should show your HD Audio analog-stereo sink
speaker-test -D pulse -t sine -c 2   # you should hear a tone
```

---

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md) for a full breakdown of root causes and how each was diagnosed.

---

## Reverting to PipeWire

If you ever want to switch back:

```bash
systemctl --user unmask pipewire pipewire.socket
systemctl --user enable --now pipewire.socket
systemctl --user disable pulseaudio.service
```
