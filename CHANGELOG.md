# Changelog

All notable changes to Smart Transcode, newest first. Entries are a high-level overview; the documentation has the details.

Website, downloads and documentation: https://smart-transcode.aarondyck.ca

## 1.07 - 2026-12-09

### New features

- Try again: a file whose result was failed or skipped can be cleared and converted again. The Video tab has a Try again button for each file, one for the ticked files and one for every failed and skipped file in the current filter. A confirmation says how many files will be cleared, and nothing is queued by the reset itself. The old results move to History > Cleared. Files missing from disk are left alone and reported, and a file a scan or queue is using is reported as busy. Nothing is reset while a scan runs. The Audio tab works the same way, and a file with a failed or skipped audio result cannot be queued until it is cleared.
- Settings > Automation > After a reset chooses what happens to a cleared file: it is queued at the next automation run (the default), or it is left for you to queue.
- Interlaced video is always deinterlaced when it is converted, for HEVC, H.264 and AV1 and on every route, CPU or GPU. The output is progressive. Settings > Video > Interlaced video chooses the frame rate: same frame rate (the default, one frame for each frame) or double frame rate (one frame for each field, smoother motion and a bigger file). The picture is sampled, so a file whose label is wrong is still handled. History has an Interlacing line for each file.
- Also convert interlaced HEVC (Settings > Video, off by default): an HEVC file that is interlaced is converted to progressive video, and a progressive one is skipped. Files labelled interlaced are queued at once; the rest are checked in the background, one at a time, only while nothing else is running.
- Subtitle tracks are recorded for each file. The Video tab shows a badge for each file's subtitles, and a click shows every track. A filter narrows the list by subtitle language, by format, or to files with an unreadable track. Before ticked files are converted, the confirmation lists what will be kept, dropped or skipped. Sidecar .srt files beside a video are listed separately. Files scanned before 1.07 are filled in quietly in the background while nothing is scanning or converting.
- Subtitle drop (Settings > Video, and each conversion profile): off by default. Keep only the chosen subtitle languages drops the tracks in other languages. Drop all subtitle tracks removes every track except forced ones. Untagged and forced tracks are always kept when languages are chosen. A file that would lose all its subtitles keeps them all. Sidecar .srt files are never deleted.
- Media servers: choose the libraries each Plex, Jellyfin or Emby server refreshes. All libraries are refreshed by default, and a library added later on the server is included. A file outside the chosen libraries is not sent to that server.
- GPU: each AMD VA-API and Intel Quick Sync device shows a vainfo check in Settings > Video and in the support report. It lists the driver and the codecs the device reports. The check runs in the background, a few seconds after startup and then every five minutes, and the result shows how old it is. A failed check only shows a label; the GPU profile stays available and the self-test still decides.
- API: a request that names a codec or QP keeps those values for its own files. The response lists the codec, QP and source (request, profile or Settings) for each file, and a file the Video tab would not offer is refused and listed with its reason.

### Enhancements

- Starting or resuming a queue by hand while the conversion window is closed asks first. The window text now says: Automatic queues run only inside this window. A queue you start by hand outside it asks first; Start anyway runs it until the window closes.
- Plex sign-in is shown only while you add a Plex server. A saved Plex server whose test is refused shows a Sign in again button.
- Path mapping suggestions stay on screen while several are added. Each added one is marked, a failed one shows its error, and the others remain available. This applies to the media server cards and to Sonarr, Radarr and Lidarr.
- GPU fallbacks are visible: a file sent to the CPU although a GPU is selected logs a warning with the reason, and Settings > Video shows the count for each route since the service started. Turning GPU encoding off in Settings is a choice and is not counted.
- Startup cleanup of leftover conversion files is safer. A leftover temporary file is deleted only when its original is proven intact, and recovered when the original is missing. A file on a share that is not mounted is left alone. The results are shown in Settings > Debug.
- Sonarr and Radarr: when tagging is on, the failed tag is removed once an item has no failed file left, and an item whose only remaining result is already efficient gets that tag.
- Savings Explorer loads the details for more than 500 folders in batches, one after another.
- Stuck-request reports in Settings > Debug say when a request has finished, instead of still running.
- Webhook setup times out with a clear message when the app does not answer.

### Bug fixes

- A .ts recording with a gap in its timestamps (a paused or joined recording) showed 0% progress for the whole CPU encode. Progress now counts the content, and the interlacing check samples the content too.
- A skipped file can run again when the profile you choose allows it. A file set to convert regardless of savings (in its profile, or in Settings for files without one) is no longer held back from the Video tab, the batch start API or the worker. Files whose settings do not allow it stay out, as before.
- A converted file that was replaced by a file of a different size is due again, so automation and the queue treat it as new. A failed or skipped file whose size changed is due again too.
- A container change whose new name is being converted from another file at that moment is skipped as "name already exists", not shown as failed. This applies to video and audio.
- A GPU that resets or loses its context during a conversion no longer fails the file. The file is converted again on the CPU, and the device is not used on the GPU again until a fresh self-test passes or you press Reset. Settings > Video shows the resets, and the support report has a GPU RESET line for each device.
- ReplayGain on an audio conversion of a Matroska file with a WebVTT subtitle track failed, because ffmpeg could not copy that track. ReplayGain now handles subtitles the way a conversion does.
- After a crash during the replacement of an audio file (container change), startup recovery no longer leaves a duplicate. Each step of the replacement was tested with a simulated crash.
- A log line for a CPU crop of an odd-sized picture is labelled EVEN SIDES at INFO level, instead of GREEN-BAR PREVENTION.
- A false scan start error is no longer written to the log.
- On a machine with no Intel GPU, Settings and the support report no longer show a Quick Sync (Intel) route with AMD driver text. A saved Quick Sync choice no longer tries an Intel device that is not there: the file goes to the CPU, the reason is recorded, and the app says that no Intel GPU was found and lists the GPUs it did find.

### Known issues

- Try again has not yet been run on a real install, and the Sonarr, Radarr and Lidarr tag removal has not yet been tested against the real apps. If a tag is not removed when you expect it, tell us on the support page with the app and its version.
- Interlaced video is tested on NVIDIA NVENC only. The AMD VA-API, Intel Quick Sync and AMF routes use the same software deinterlacing, but their command lines are checked by tests and have not been run on those GPUs in this release.
- Telecined film (3:2 pulldown, common on old DVDs of films) is deinterlaced on every frame, which softens the clean frames too. Inverse telecine is not done yet.
- Double frame rate makes files bigger, and some may then be larger than the original and skipped.
- The background check for Also convert interlaced HEVC runs only while nothing else is running, so a large library can take a long time to finish.
- The subtitle database is filled in quietly for existing libraries, and that can take a long time on a large library. Subtitle drop has not yet been run on a real library.
- The vainfo check has been tested with a stand-in vainfo, not yet on real AMD or Intel hardware in this release.
- GPU reset detection reads the error messages that the AMD driver prints. The messages for Intel Quick Sync and NVIDIA have not been reproduced on hardware, so a reset there may not be recognised.
- If the app stops during a conversion and the original was then moved or renamed, startup recovery treats the original as missing and may leave a duplicate next to the moved file. No data is lost.
- Audio loudness normalization and ReplayGain have not been checked on a set of real files covering every channel layout.
- Intel Quick Sync is untested by the maintainer, and its GPU route is on by default. If its output checks fail three times, its encoder turns off and Settings > Video shows a warning. Reports from Intel systems are welcome, working or not: attach the support report (Settings > Debug > Copy support report) and the History details of a file that failed.
- Some frame sizes use the CPU on Intel, AMD and AMF: a size the GPU cannot take goes to the CPU (libx265) even when a GPU profile is selected. The reason is recorded on the file in History.
- Choosing one of several NVIDIA or Intel GPUs is untested on real hardware.
- GPU drivers come with the image. A GPU that needs a newer driver needs a newer image.
- Plex, Jellyfin and Emby are not yet tested against real servers of those kinds. The library list was checked against one Jellyfin server; which libraries are refreshed was checked with test doubles, not on a live server.
- The webhook login is tested against the apps' API definitions and test doubles only. If Create webhook reports success but no events arrive, tell us the app and its version on the support page.
- The Unraid template and its documentation page have not yet been run on an Unraid server by the author.
- The installer may print "Could not reach the Audio API on port 3399" even though Smart Transcode is working. If the app opens and converts as usual, you can ignore the message.
- Recovery after a real interrupted conversion is not yet tested on a real library. The recovery checks used a stand-in file in place of a real interrupted encode.
- Stopping the app during the final replace step of a conversion is not yet tested. The test suite has no way to stop it at that exact point.
- Refreshing Jellyfin, Plex or Emby after a conversion is not yet tested on real servers. Which libraries are refreshed was checked with test doubles.
- Intel and Unraid hardware is not yet tested. The Intel Quick Sync route and the Unraid template have not been run on that hardware for this release.
- Conversions in the bare-metal (non-Docker) app on a real library are not yet tested. Only read-only checks were run on the bare-metal app; the conversion tests ran in Docker on a test library.

## 1.06 - 2026-12-08

### New features

- WebVTT subtitles in Matroska files, which ffmpeg cannot read and which made the whole conversion fail, are converted to SRT by default. Settings > Video, and each Automation or conversion profile, can keep an exact copy instead, copied with mkvmerge when it is installed. A file with a subtitle track in another format ffmpeg cannot read is skipped and left untouched, with the status "Skipped (unreadable subtitles)".
- .m2ts (Blu-ray and AVCHD), .mpg and .mpeg files are scanned and converted to MKV, like .ts. Files inside a BDMV folder are never listed or converted.
- Lidarr is a third app for music, with its own tab under Settings > Integrations. It is off by default. Root folders have a Music type, and a track is skipped when Lidarr's quality profile for its artist does not allow the new quality. Lidarr's names for a converted track are MP3 at every constant-bitrate tier from 8 to 320 kbps, AAC at 192, 256 or 320 kbps or AAC-VBR, and FLAC, 24-bit FLAC or ALAC.
- Unraid: a template for the Docker image, with an Unraid install tab and a documentation page for its settings, GPU setup (NVIDIA, Intel and AMD), first run and updating.

### Enhancements

- Upgrade note: re-create the Sonarr and Radarr webhooks. A webhook now logs in with a username and password instead of carrying its secret in the address. Webhooks made by 1.05 are refused, so their events stop until you press Create webhook on the Sonarr or Radarr tab. Each app shows a banner until its webhook is re-created. The old secrets are replaced once, when 1.06 first starts.
- Upgrade note: allowed host names are open by default. With no names listed, the page opens at any host name. To limit it, list your names under Settings > Security, or in SMART_TRANSCODE_ALLOWED_HOSTS.
- Upgrade note: GPU encoding now covers every frame size a device can take, not only 1080p. AMD VA-API uses the GPU by default, for each size whose self-test passes. To keep AMD on the CPU, turn off "Use the GPU when the self-test passes" in the GPU encoding section of Settings > Video.
- Upgrade note: the Docker image pins its ffmpeg package version, so rebuilding the image does not move to a newer ffmpeg by itself.
- Audio tracks that Matroska cannot hold, such as ADPCM from an AVI, are written as lossless PCM in video conversions, and History notes each one.
- Embedded cover art is kept in video conversions and checked with the other tracks.
- Linux installer: installs mkvtoolnix (mkvmerge) when the distribution provides it, for exact WebVTT copies. On RHEL, Rocky and Alma 9 it is not in the base repositories or EPEL, so the install continues without it. The installer also checks the audio table, sets up prerequisites without prompting when run unattended, and no longer suggests a host name by default.
- Third-party licence notices: the Docker image carries the licence notices and licence texts of the software it includes, with the exact Debian package versions, and the website's legal page lists them.
- GPU encoding at every frame size the device takes, for Intel Quick Sync, AMD VA-API and NVIDIA NVENC. Each size class (exact, rows padded, columns padded, both) has its own self-test, and every GPU output is checked for its width, height and clean edges before it can replace the source. A check that fails is converted again on the CPU, and History says why.
- Sizes the GPU cannot take go to the CPU, and History says why: too small or too large for the device, odd sizes that cannot be padded exactly, a source codec the device cannot decode, and 10-bit HEVC or AV1 on AMD and Intel (the GPU path writes 8-bit).
- AMD VA-API pads frames whose sides are not a multiple of its block size by mirroring the edge, and writes the picture window back. Each device's self-test and output check are recorded in the support report.
- Starting or resuming a queue by hand while the conversion window is closed now asks first, with Start anyway, Wait for the window (the queue waits paused until the window opens) and Cancel choices.
- Sonarr and Radarr: the path check suggests the mapping that would make a mismatched folder line up. When several fit equally, up to three are offered as choices. The tagging preview lets you choose the root folder.
- Security: security headers added and further audit fixes.

### Bug fixes

- Upgrade note: earlier versions could add extra columns to 720-wide videos converted with AMD GPUs on installs outside Docker, and the original file was replaced. 1.06 fixes this. If you converted 720-wide video with an AMD GPU before 1.06 on such an install, check those files for extra columns, such as a strip along the right edge.
- Upgrade note: a root folder from 1.04 or earlier, with no Sonarr or Radarr set up when you upgraded, now follows its type. Folders that 1.05 stored as None stay None; set each one's Integration by hand once you add an app.
- Encoding device: a job whose device was never chosen used the CPU without saying so, while Settings showed the first GPU. Settings saves the GPU it shows when it first opens, and a job with no device chosen uses the saved device, or else the first one listed. With no usable GPU a job stays on the CPU and nothing is saved, so a GPU that appears later is used. An explicit CPU choice is kept. History shows the choice for each file of such a job.
- Video tab status filter: Failed and Skipped (other) are choices of their own. Failed and other skipped files were counted as Already optimized before, and their badges now show the real status.
- Symbolic links: if a container change would leave a link pointing at a name that no longer exists, the link is re-pointed to the converted file.

### Known issues

- Upgrade note: Intel Quick Sync is on by default, and the maintainer has not tested it on Intel hardware. After three failed output checks its encoder turns off, files stay on the CPU, and Settings > Video shows a warning that asks for a support ticket. Reports from Intel systems are welcome, working or not: attach the support report (Settings > Debug > Copy support report) and the History details of a file that failed.
- Some frame sizes use the CPU on Intel, AMD and AMF: a frame size the GPU cannot take goes to the CPU (libx265) even when a GPU profile is selected: a size below or above what the device takes, an odd size, a size AMD AMF cannot take without padding, a 10-bit HEVC or AV1 source on AMD or Intel, and a source codec the device cannot decode. On Intel Quick Sync and AMD VA-API the other sizes use the GPU, with padding for each size class (GPU encoding, Settings > Video). NVIDIA is not affected. The reason is recorded on the file in History.
- Choosing one of several NVIDIA or Intel GPUs is untested on real hardware: every GPU is listed as its own encoder in Settings > Video, and the choice is passed to ffmpeg as -gpu (NVENC) or the Quick Sync device. The command lines are checked in the test suite, but a machine with two NVIDIA cards, or two Intel GPUs, has not been run with a non-default card yet. Try the card you want on a short file first, and if it converts on the wrong card or falls back to the CPU, tell us on the support page.
- A fallback to the CPU is not shown in Settings: when a file is sent to the CPU although a GPU is chosen, Settings does not show it. The routing is logged as a warning, GPU ROUTE TO CPU, the first time each reason comes up, and the support report lists the routes taken since the service started. Each file's details in History have an Encoder route line with the reason.
- The interlaced flag is not kept with HEVC and GPU encodes: the output does not keep the source's interlaced flag, so a player may show an interlaced picture as progressive, with combing lines. An option to keep the flag is planned for 1.07. No workaround is known; check a converted interlaced file before you convert a library of them.
- GPU drivers come with the image: the Docker image bundles its GPU drivers, and the app cannot install newer ones while it runs. A GPU that needs a driver newer than the one in the image needs a newer image. Installing drivers at run time is not scheduled.
- The webhook login is not yet tested against each real app: it is tested against the apps' API definitions and test doubles only. If Create webhook reports success but no events arrive, tell us the app and its version on the support page.
- Plex, Jellyfin and Emby are not yet tested against real servers of those kinds, so they may not behave exactly as the Integrations settings describe. If you use one, tell us what you see on the support page.
- A .ts recording shows 0% progress with a CPU encode: for some .ts recordings encoded on the CPU, the Queue tab shows 0% progress during the conversion. A fix is planned for 1.07.
- A skipped file is not run again by choosing another profile: a file that was skipped, for example as Skipped (unreadable subtitles), stays skipped when you tick it and choose a different profile, because the Video tab leaves skipped files out of Convert. Automation offers such a file again only when its size changes. A fix is planned for 1.07.
- The installer may print "Could not reach the Audio API on port 3399" even though Smart Transcode is working. If the app opens and converts as usual, you can ignore the message.
- The Unraid template and its documentation page have not yet been run on an Unraid server by the author. If a step does not match what you see, tell us on the support page, with the Unraid version and the settings you used.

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
