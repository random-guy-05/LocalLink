<p align="center"><img src="assets/icon.png" width="112" alt="LocalLink icon"></p>

# LocalLink

Control one Mac from another over Tailscale. The host streams video and system audio. The viewer sends keyboard and mouse input.

[Download the v0.5.3 prerelease](https://github.com/random-guy-05/LocalLink/releases/tag/v0.5.3) · [Pair two Macs](#setup) · [Build from source](#build) · [Changelog](CHANGELOG.md)

![LocalLink dashboard](assets/preview.png)

## Download

| DMG | macOS |
|---|---|
| [LocalLink-0.5.3-universal.dmg](https://github.com/random-guy-05/LocalLink/releases/download/v0.5.3/LocalLink-0.5.3-universal.dmg) | 14 Sonoma or later |
| [LocalLink-0.5.3-legacy-macos12.3-universal.dmg](https://github.com/random-guy-05/LocalLink/releases/download/v0.5.3/LocalLink-0.5.3-legacy-macos12.3-universal.dmg) | 12.3 Monterey and 13 Ventura |

You can mix builds. Monterey hosts lack system audio and require manual setup in **Users & Groups → Login Items**. Two-Mac sessions on Monterey and Ventura remain untested.

Builds are ad-hoc signed and not notarized. If macOS blocks the app, use [Privacy & Security → Open Anyway](https://support.apple.com/102445).

### Verify a download

Compare the DMG with the [release checksums](checksums/v0.5.3.txt) before mounting it.

```sh
# Sonoma and later
bash scripts/verify-download.sh ~/Downloads/LocalLink-0.5.3-universal.dmg

# Monterey 12.3 and Ventura
bash scripts/verify-download.sh ~/Downloads/LocalLink-0.5.3-legacy-macos12.3-universal.dmg
```

Without a checkout, run `shasum -a 256` on the DMG and compare the result with the [release checksum file](https://github.com/random-guy-05/LocalLink/releases/download/v0.5.3/SHA256SUMS.txt).

## Setup

1. Install LocalLink in Applications on both Macs and keep [Tailscale](https://tailscale.com/download/mac) connected on both.
2. On the host, open **This Mac** and grant LocalLink Screen Recording and Accessibility. Restart LocalLink after granting Screen Recording.
3. Click **Start sharing this Mac**, then **Copy key**. Keep the host awake, signed in and running LocalLink.
4. On the viewer, enter the host's Tailscale IP or hostname, paste the key and click **Connect to Mac**.

### Controls

| Action | Shortcut |
|---|---|
| Toggle full screen | Green window button or Control–Command–F |
| Release or recapture input | Control–Option–Command–Escape |
| Disconnect | Command–Shift–D, or close the viewer |
| Scaling (Fit, Fill, Actual Pixels) | Toolbar at the top edge |

Dropped connections retry automatically. Disconnect manually to stop retries. The host must stay awake and unlocked.

## Security

Anyone with the pairing key can connect while sharing is on. Keep it private. The listener may bind outside Tailscale. Restrict port 48100 and never forward it publicly.

LocalLink uses TLS with a pre-shared key and disables session resumption. The suite alone lacks forward secrecy. Tailscale adds a second encrypted layer.

## Limitations

One display, one viewer, SDR 8-bit 4:2:0. No clipboard, file transfer, HDR or monitor picker. TCP can stall on packet loss. There's no adaptive bitrate or A/V clock sync yet.

## Quality profiles

| Profile | Maximum | Bitrate |
|---|---|---|
| Retina (default) | 3840 × 2160, 60 fps | 70 Mbps |
| Studio | 5120 × 3200, 60 fps | 120 Mbps |
| Balanced | 2560 × 1600, 60 fps | 35 Mbps |
| Travel | 1920 × 1080, 60 fps | 12 Mbps |

These are upper bounds: LocalLink never upscales and keeps the host's aspect ratio. HEVC is on by default; turn it off for H.264 on older hardware. Audio adds about 3.1 Mbps. The toolbar's FPS counts decoded frames, and its RTT is network round trip, not click-to-photon latency.

## Build

Requires Xcode (Command Line Tools alone lack the SwiftUI macro plugin). No third-party dependencies.

```sh
bash scripts/build.sh                                              # Standard, this Mac's architecture
LOCALLINK_ARCHS="x86_64 arm64" bash scripts/build.sh               # Standard, universal
LOCALLINK_VARIANT=legacy LOCALLINK_ARCHS="x86_64 arm64" bash scripts/build.sh
bash scripts/test.sh                                               # add LOCALLINK_VARIANT=legacy for Legacy
dist/legacy/LocalLink.app/Contents/MacOS/LocalLink --legacy-ui-smoke-test
```

Builds go to `dist/LocalLink.app` or `dist/legacy/LocalLink.app`. Tests use synthetic frames and loopback traffic.

### Package a DMG

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements-release.txt
DMGBUILD=.venv/bin/dmgbuild bash scripts/release.sh               # add LOCALLINK_VARIANT=legacy for Legacy
```
