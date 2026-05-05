# Troubleshooting Notes

Full diagnosis log from a real Ubuntu VMware guest where audio was completely broken.

---

## Root Causes Found (in order of discovery)

### 1. `pipewire-pulse.service` was masked

PipeWire's PulseAudio compatibility layer was masked, so the socket at `/run/user/1000/pulse/native` never opened. Every app using the PulseAudio API failed with `Connection refused`.

**Evidence:**
```
pipewire-pulse.service  → masked
pipewire-pulse.socket   → "Socket service not loaded, refusing"
pactl info              → Connection refused
```

**Fix:**
```bash
systemctl --user unmask pipewire-pulse.service
systemctl --user start pipewire-pulse.socket
```

---

### 2. WirePlumber override disabled audio entirely

A file at `~/.config/wireplumber/wireplumber.conf.d/99-no-audio.conf` contained:

```
wireplumber.profiles = {
  main = {
    hardware.audio    = disabled
    hardware.bluetooth = disabled
  }
}
```

This caused WirePlumber to enumerate zero audio devices. `wpctl status` showed an empty `Audio > Devices` section and only a `Dummy Output` sink.

**Fix:**
```bash
rm ~/.config/wireplumber/wireplumber.conf.d/99-no-audio.conf
systemctl --user restart wireplumber
```

---

### 3. PipeWire still jittery after fix → switched to PulseAudio

Even after restoring PipeWire, sound quality was unreliable. Switched to native PulseAudio 17.0 which is more stable for VMware audio emulation.

```bash
systemctl --user mask    pipewire pipewire.socket
systemctl --user unmask  pulseaudio pulseaudio.socket
systemctl --user enable --now pulseaudio.service
```

---

### 4. PulseAudio configured but still no sound → VMware host issue

`paplay` and `aplay` both exited 0 with no errors, but the user heard nothing. The Linux audio stack was working perfectly. The issue was on the **host machine**:

**VMware Settings → Sound Card → "Connected" was unchecked.**

Audio was being sent to the virtual sound card but VMware wasn't forwarding it to the host speakers.

**Fix:** On the host, open VM Settings → Sound Card → tick **Connected**.

---

## Useful Diagnostic Commands

```bash
# Check what audio server is running
pactl info

# List audio devices seen by WirePlumber
wpctl status

# List ALSA hardware devices
aplay -l

# Test ALSA directly (bypasses PulseAudio/PipeWire)
aplay -D plughw:0,0 /usr/share/sounds/alsa/Front_Left.wav

# Test through PulseAudio
paplay /usr/share/sounds/alsa/Front_Left.wav
speaker-test -D pulse -t sine -f 1000 -c 2

# Check mixer levels
amixer -c 0 sget Master

# View PulseAudio service logs
journalctl --user -u pulseaudio -n 50
```

---

## System Info (from the diagnosed machine)

| Item | Value |
|------|-------|
| OS | Ubuntu (Linux 6.17.0-22-generic) |
| Audio hardware | VMware HD Audio Controller (PCI 01:01.0) |
| ALSA card | Generic HD-Audio Generic, card 0 |
| PipeWire version | 1.4.7 |
| PulseAudio version | 17.0 |
| Final audio stack | PulseAudio 17.0 native |
