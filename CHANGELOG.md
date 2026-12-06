# Changelog

All notable changes to Smart Transcode, newest first. Entries are a high-level overview; the documentation has the details.

Website, downloads and documentation: https://smart-transcode.aarondyck.ca

## 1.05 - 2026-12-06

- Sign in with Plex: sign in with your Plex account and pick a server from the list. The app checks each of the server's addresses from this machine and prefers the ones it can reach, including plex.direct addresses. Test connection also checks whether the server's address resolves from this machine.
- Fixed a failed conversion when Intel Quick Sync (QSV) hardware decoding was on and the encode fell back to software (issue #2).
- The Docker image checks its bundled GPU drivers when it is built.
- Settings > Integrations is split into sub-tabs: Global, Sonarr, Radarr, Media Servers and Notifications.
- Sonarr and Radarr each have their own settings: address, API key, path mappings, webhook, wait times, target height from the quality profile, tags and more. Create webhook asks before it replaces an existing webhook.
- Global holds the webhook address only. If none is saved, the address is recovered automatically from the Sonarr or Radarr webhook when you upgrade.
- Each Sonarr and Radarr card can be collapsed to its Use checkbox.
- The conversion window moved to Settings > General. Hard-linked files and skipping busy files moved to Settings > Security.
- Root folders have an Integration setting (automatic from the folder type, Sonarr, Radarr or none) in the root folder dialog and the Add Root dialog. After an upgrade, existing root folders keep their current behaviour until the first Sonarr or Radarr refresh settles who owns them.
- A path mapping check warns, and can be dismissed, when an app's folders do not match your root folders.
- Media server cards: refresh errors are shown against the address they belong to, and each card has one status area.

## 1.04 - 2026-12-04

- Audio conversion can write ReplayGain tags instead of re-encoding. The file is copied unchanged and gets ReplayGain track gain and peak tags, measured from its first selected track. It is available in Advanced mode and can be saved in profiles and presets.
- Audio-only files (.m4a, .mka, .flac, .mp3, .ogg, .opus) are found by the Audio scan and can be converted. Settings > Audio chooses whether to skip them or change their container when the new codec does not fit.
- Per-file conversion profiles: "Apply profile" on the Video and Audio tabs gives the selected files a saved profile. The Queue tab shows the profile each file was queued with, and a waiting file can be given a different one.
- Conversion window (Settings > Integrations): conversions run only on the days and hours you set. Automatic and resumed queues wait outside the window. When it closes, running queues pause, and the file in progress either finishes or stops and goes back in the queue, as you choose.
- Notifications (Settings > Integrations): a message can be sent to ntfy, Discord, Gotify or a generic webhook when a conversion finishes or fails.
- Media servers (Settings > Integrations): after a conversion, Plex, Jellyfin or Emby is asked to refresh the file, so it shows the new size and format.
- Sonarr / Radarr: optional tags for files that failed or were skipped, and for files that are already efficient, plus a job that applies them to the existing history.
- Settings file: download your settings and load them on another installation. A preview shows what will change before anything is written. Passwords, API keys, tokens and notification addresses are never included.
- Video and Audio tabs: a name search shows only the files and folders whose path contains every word you type, in any letter case. Selected files that the search hides stay selected, and select all ticks only the files shown.
- The page opens on the Queue tab while queued video or audio work is unfinished (a paused queue counts). Otherwise it opens on the Video tab.
- The Queue tab clears a queue once every file in it has finished, so files added later start a new queue.
- A file that fails with an unexpected error is marked as failed, instead of leaving the queue stuck part way through.
- Files skipped as busy, hard-linked or changed are no longer converted again after a service restart.
- Upgrade note: root folders are enforced more strictly. Queues, automation, resumed batches, audio backups and saved scans now refuse files outside your root folders.
- Upgrade note: symlinks that point outside the root folders are ignored by default, so they are not scanned, converted or used by Sonarr / Radarr. To include them, turn on "Follow symlinks that point outside the root folders" in Settings > General and confirm the risk.
- Upgrade note: if you change the address of Sonarr, Radarr or a media server, its saved API key or token is cleared and must be typed again. A key is never sent to a different server.
- Upgrade note: when a conversion would change a file's container and a file with the new name already exists, the existing file is never overwritten. The job fails with a "Cannot change container" message and the original is left as it is.

## 1.03 - 2026-12-02

- Audio conversion can now normalize loudness to a target you choose, so quiet and loud tracks end up at a similar level. The target, true-peak limit, loudness range, method and skip threshold are all configurable in profiles and in Settings > Audio.
- After a converted file replaces the original, the app checks that its audio tracks are still there.

## 1.02 - 2026-11-04

- Savings Explorer: the Original and Current sizes now stay the same whichever of the Video conversion and Audio conversion checkboxes are ticked. Only Space Saved changes with the selection, and the saved-space figures in the charts follow it too.
- Added a community Leaderboard. The Savings Explorer has a new Export button that makes a code with your root folder's savings, which you can submit anonymously on the Smart Transcode website. Nothing is sent automatically, and the code contains no folder or file names.
- The website now has a Leaderboard page, sortable by space saved or percentage saved, with a detail view for each entry. It also has new documentation.

## 1.01 - 2026-11-03

- Security improvements throughout the application.
- A reworked installer for Linux service installations, which also handles upgrading, rolling back and uninstalling.
- Matching updates to the Docker and Podman setup and to the documentation.

## 1.0 - 2026-10-29

- Initial release.
