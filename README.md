# Smart Transcode

Smart Transcode converts a video and audio library to efficient codecs from a web page, using your GPU (NVIDIA, Intel,
AMD) or CPU. It runs as a Linux service or in Docker / Podman, and every result is verified before it replaces the
original.

**This repository is for support and downloads. It contains no source code.** Smart Transcode is not open source.

**[Website](https://smart-transcode.aarondyck.ca)** · **[Install](https://smart-transcode.aarondyck.ca/install)** ·
**[Documentation](https://smart-transcode.aarondyck.ca/docs/)** · **[Releases](../../releases)** ·
**[Changelog](CHANGELOG.md)** · **[Discussions](../../discussions)**

![The Video tab: a folder tree showing which files are ready to convert](https://smart-transcode.aarondyck.ca/img/video-tree.png)

## What it does

### Video

- **GPU first:** NVIDIA NVENC, Intel Quick Sync / VA-API or AMD VA-API, with CPU (libx265) as a fallback. Several
  files can run at once.
- **AMD integrated graphics (video engine VCN 3.1.x or 4.0.2, such as Ryzen 7000):** from 1.09 video is decoded on the
  CPU and the GPU still encodes. Releases up to 1.08 decode on the GPU on these chips, which can hang it until a restart.
  See the [known issues](https://smart-transcode.aarondyck.ca/docs/troubleshooting/known-issues).
- **Converts what is worth converting:** resolution-aware bitrate thresholds skip files that are already efficient,
  and HEVC, AV1 and VP9 files are left alone.
- **Your choice of codec:** HEVC (H.265) by default, or H.264 or VP9; AV1 and H.266 (VVC) are experimental.
- **Knows your GPU:** a catalogue of Intel, NVIDIA and AMD GPU generations decides what each card is given, and
  Settings shows the card's status. See [Supported GPUs](https://smart-transcode.aarondyck.ca/docs/supported-gpus).
- **Built for large libraries:** a folder tree with tick boxes and filters.

### Audio

- Converts audio tracks without touching the video, to any codec your ffmpeg can encode (AAC, AC-3, E-AC-3, Opus,
  FLAC and more).
- Selects tracks by language, track number or name, and saves your settings as presets.
- Normalizes loudness to a target you choose.
- Can keep a backup of each original for a number of days (off by default), and can export the tracks a conversion
  removes to their own files first.
- Music files (FLAC, MP3, M4A, Ogg, Opus) are converted too.

### Queue, history and automation

- Pause, resume, stop or add files to a running queue. A paused queue stays paused across a restart.
- History records each file's size before and after, the encoder, the time taken and why a file was skipped or failed.
- The Savings Explorer totals the space saved, and you can submit it anonymously to the
  [Leaderboard](https://smart-transcode.aarondyck.ca/leaderboard) if you wish.
- Automation can watch folders and queue new files using named conversion profiles.

### Sonarr, Radarr, Lidarr and media servers (optional)

- Asks Sonarr, Radarr or Lidarr to rescan a file after it is replaced, and Plex, Jellyfin or Emby to look at it again.
- Leaves files alone while they are being downloaded or imported.
- Filters by library, monitored state and tag, and can limit height to what the quality profile allows.
- Replaces damaged files through Sonarr, Radarr or Lidarr when you ask it to.
- Sends notifications to ntfy, Discord, Gotify, Home Assistant or a webhook.

### Safety and access

- Each result is checked (duration, streams, codecs) before it replaces the original.
- A result that is larger is thrown away, and a file that changed during conversion is not overwritten.
- Video and audio with decode errors throughout are marked Damaged source instead of being converted.
- Optional login with multiple users, separate permissions and trusted networks, and API keys for scripts.

**Converted video replaces the original and no copy is kept.** Try one file first, and keep your own backup of
anything you cannot replace.

## Screenshots

![The Queue tab with conversions running](https://smart-transcode.aarondyck.ca/img/queue-running.png)

![The Audio tab](https://smart-transcode.aarondyck.ca/img/audio-tab.png)

![The Savings Explorer](https://smart-transcode.aarondyck.ca/img/savings-folder.png)

## Requirements

| | Linux service | Docker / Podman |
| --- | --- | --- |
| System | Linux with systemd | Linux x86-64 (`linux/amd64`) |
| Software | Python 3.9 or newer, ffmpeg | Docker Engine with Compose, or Podman 4.4 or newer |
| GPU (optional) | ffmpeg with your GPU's encoder | GPU driver (NVIDIA also needs the NVIDIA Container Toolkit) |

## Install

**Docker or Podman** (recommended if you are unsure): the image is `aarondyck/smart-transcode`. Follow the
[Docker guide](https://smart-transcode.aarondyck.ca/docs/docker) or
[Podman guide](https://smart-transcode.aarondyck.ca/docs/podman).

**Linux service:**

```bash
cd ~    # unpack in your home folder or /tmp, not in /opt
wget https://smart-transcode.aarondyck.ca/downloads/smart-transcode-latest.tar.gz
tar xzf smart-transcode-latest.tar.gz
cd smart-transcode
sudo ./install.sh
```

**Unraid:** a Community Apps template has been approved. Once it is listed, search for `smart-transcode` in the Apps tab.

Then open `http://your-server:8080` and follow
[Getting started](https://smart-transcode.aarondyck.ca/docs/getting-started). A new install has no login, so turn on
authentication before others can reach it.

## Questions and ideas

Ask how something works, or talk over an idea, in [Discussions](https://github.com/aarondyck/smarttranscode/discussions).

## Report a problem or request a feature

[Open an issue](../../issues/new/choose) and pick the form that fits.

1. Check the [troubleshooting pages](https://smart-transcode.aarondyck.ca/docs/troubleshooting/) first; they are specific to
   how you run it (Linux service, Docker or Podman).
2. In Smart Transcode open **Settings → Debug → Report a problem** and press **Copy support report**. Paste it into the
   issue. It holds the version, platform, ffmpeg and encoders and the latest warnings, with folder and file paths and
   IP addresses removed. Read it before you post it; this repository is public.
3. Say what you expected, what happened, and the steps that led to it.

Please do not post passwords, API keys or private addresses in an issue.

Security problems: do not open a public issue. Use **Security → Report a vulnerability** on this repository.

## Copyright

© Aaron Dyck. All rights reserved. See [LICENSE.md](LICENSE.md) and the
[legal page](https://smart-transcode.aarondyck.ca/legal).
