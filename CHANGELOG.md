# Changelog

All notable changes to Smart Transcode, newest first. Entries are a high-level overview; the documentation has the details.

Website, downloads and documentation: https://smart-transcode.aarondyck.ca

## 1.11 - 2026-12-20

### New features

- Subtitle picker: in the Convert confirmation, Show each file and click a file to choose which of its subtitle tracks are kept (Select all, Drop all, Reset to rules); Save updates the confirmation, and Convert applies the choice to that file only. Forced tracks are always kept, and a file whose tracks changed since the choice is skipped with a reason.
- Convert anyway: in the History details (or the queue's More information) of a Damaged source file, managers and admins can convert that one file after a confirmation; only that conversion is not stopped by the source check, and the setting stays as it is.
- Audio details: in the Audio tab, each audio-only file (FLAC, MP3, WAV, WavPack, M4A and others) shows its bitrate, sample rate, bit depth (lossless files) and duration, for example "971 kbps avg · 44.1 kHz · 16-bit · 2:09". A variable-bitrate MP3 is marked VBR, and a bitrate that is an average over the file (lossless, AAC, Opus, Vorbis) is marked avg. Embedded cover art is not counted in the bitrate. A value that cannot be known is left out. Files scanned before 1.11 get their details from a background read, one file at a time and only while no scan or conversion is running (Scan Status: Audio details fill); until then their rows show the sample rate and duration.
- API keys (Settings > Security > API keys, and `smart-transcode-auth key`): scripts and other programs can call the API with a key instead of a login, for example to pause the queues, wait for the files converting now to finish, upgrade, and resume. A key is sent in an `Authorization: Bearer` or `X-API-Key` header (never in a URL), has the Viewer, Operator or Manager permission level (never Users and security, so it cannot manage users or keys), and acts with exactly that level in every authentication mode. It is shown once, with a Copy button, when it is created; only a hash is stored. Keys can expire, be revoked or deleted, and the list shows when each was last used. Refused keys count towards the failed-login throttle, and key creation, revocation, refusals and changes made with a key are written to the log. Keys belong to the node they were created on, like users.
- Cluster Upgrade button (Settings > Nodes, admins, cluster members only): prepares this node for an upgrade with the same three in-flight choices as the installer, shows its progress, the upgrade order (settings owner last), the exact install commands for this node (Linux or Docker), Return to work, and whether the node is back in the cluster on the new release; the install itself still runs on the node.
- Replace damaged files (History, managers and admins, with Sonarr or Radarr set up): tick several Damaged source files, review what would be sent for each file (Sonarr or Radarr deletes the file, into its recycle bin if one is set; the episode or movie is monitored again if needed; the release is blocklisted if you keep that choice; a search is sent), then confirm. Files that cannot be replaced are listed with the reason and left out. The files are replaced one at a time, each with its own result, and Stop ends the run after the current file. Nothing is sent before you confirm, at most 50 files are taken at once, and this app never deletes a file itself. API: `POST /api/source-check/replace-preview` (reads Sonarr and Radarr only).
- Replace files converted with decode errors: Replace damaged files... can also list files that were converted although their source had decode errors (Converted with decode errors), or both kinds, each row labelled; nothing is ticked at first. For such a file the conversion replaced the original, so the file Sonarr or Radarr deletes is the converted file now in the library, and the review says so. When Sonarr or Radarr still lists a converted file under its name before the conversion (for example .avi), the Replace of that file, once confirmed, first asks Sonarr to rescan the series (or Radarr the movie), waits up to a minute, and goes on only if the converted file is then listed; otherwise nothing is deleted and the reason is shown. A converted file that changed since the conversion is left out with the reason. The button shows when either kind exists. API: `kind` (`damaged`, the default, `converted` or `any`) on `POST /api/source-check/replace-preview`, `POST /api/source-check/replace` and `GET /api/source-check/replace-options`.
- Cluster setup script (Linux package installs): `sudo ./cluster-setup.sh` from the package turns clustering on and creates a cluster or joins one, with questions and defaults like the installer: this node's name, its addresses (found on the machine, to pick from), the member's address and join code (hidden), Replace or Merge, and the roles. It checks the clustering packages (and installs them after asking), the clock and the firewall, writes `SMART_TRANSCODE_CLUSTER=1` into `/etc/smart-transcode.env` (a copy is kept in `/var/backups/smart-transcode/`), restarts the service and then uses the same API as Settings > Nodes; with login on it asks for an admin login, which is not saved. `--enable-only` only turns clustering on, `--off` turns it off (the cluster data stays), `--dry-run` shows what would change, and every question has an option for unattended use (see `--help`).

### Enhancements

- Adding files to a queue takes two clicks again: Convert (Add to queue while a queue runs) on the Video tab's bar, and the new Add to queue on the Audio tab's bar, go straight to the confirmation. The confirmation shows the settings in one line (for example "HEVC (H.265), QP 24, no downscale"); Options opens the codec, quality, downscale and savings cards (codec, bitrate, backup or loudness on the Audio tab), and a change there is saved as the setting. Options... on the bar still opens the options pop-up, whose button now saves and closes. The Audio tab uses the same styled confirmation instead of the browser's dialog.
- Don't ask again for plain additions (in the confirmation; Settings > General > Ask before adding files to a queue turns asking back on): plain additions are then added with one click, and a message with Undo takes the files out of the queue again for 30 seconds. A file that has already started converting is stopped and removed too; its original is not changed. The choice belongs to each user and follows them to every browser (users with the Convert permission can change their own); without a login (authentication off, or a trusted network) one choice is kept for those visits. API keys are never asked. API: `GET` and `PUT /api/auth/me/preferences`. The confirmation is still shown when subtitle or audio tracks would be dropped, files hidden by the search or filters are included, selected files are left out, files have their own profile, "convert regardless of savings" is on, or unnamed tracks were reviewed; the conversion window question is asked as before.
- Try again: Clear and queue clears the results, then adds the files to the queue through the same confirmation. Clear alone stays.
- Replace with Sonarr or Radarr removes the file from this app's library as soon as Sonarr or Radarr confirms the delete: the Video tab, the root folder figures and the savings stop counting it at once instead of at the next scan, and a waiting queue entry for it is removed. Its History entry stays, marked Replaced or deleted, with the steps of the replace in its details, and it is not offered for Replace again. When a new file under the same name gets a result (for example the replacement is converted), that entry moves to History > Cleared instead of being overwritten, also after a delete Sonarr or Radarr reported itself. When the delete fails or is refused, nothing changes. The replacement Sonarr or Radarr imports later is scanned as a new file.
- Web site Leaderboard page: the two notes above the standings ("Nothing is sent until you say Yes" and "Unverified entries are listed but not ranked") are collapsed to their titles and open when clicked, so the standings are near the top of the page.
- Converted with decode errors: History's status filter and a new Source check filter in the Video tab find files the damaged source check flagged, with counts: Damaged source (not converted), Converted with decode errors (converted under Warn only, or with errors below the stop limit) and No decode errors recorded. API: `GET /api/history/decode-errors`.
- Faster page load and background checks on large databases: the list of running scans no longer reads every saved scan record, and saved batch and scan lookups use the database index instead of reading the whole settings table.
- Settings > Root Folders: the table updates by itself when a scan or a conversion finishes (while Settings is open, or when it is opened next), and each figure shows how many files it counts when you hover over it.
- History tab: Conversion history and Scan history are read from the server one page at a time, so the tab opens quickly on a large history, and the whole history can now be reached (the lists used to stop at the newest 1,000 entries of each type). Below each list are First, Previous, Next and Last, the rows shown ("101–200 of 33,310") and Rows per page: 25, 50, 100 (the default), 250, 1,000 or All. The choice is kept per browser; All loads the whole filtered list in one request, drawn a screenful at a time. The totals and the status counts cover the whole history. Changing a filter, the search or the sort goes back to the first page. A later page stays on the same rows while new results arrive and when you switch tabs; the first page shows new results as they come in. The search also matches the new name of an audio file that was renamed, and Include path applies to audio and cleared entries too. API: `GET /api/history/page` and `GET /api/history/scans/page` (existing history routes are unchanged).
- Scans record a file as gone only when they can trust what they saw: not while a root folder is empty or cannot be read (a share that is not mounted), not below folders the scan could not read or below an empty mount point, and not for a file that is on disk but could not be read. When most of a folder disappears at once, the next scan must agree first. Recording a file as gone only hides it; nothing on disk changes and no history is deleted.
- GPU self-test hold: while the GPU a queue encodes on is running its self-test (after a start, a Settings or profile change, a Reset, or Run self-test), no new file starts; the waiting files start by themselves when the test ends. The Queue tab says "Paused for the GPU self-test" with the GPU's name. Files converting already carry on, queues on the CPU or on another GPU are not held, and the hold is separate from Pause and Resume. A test that fails holds nothing, and one that runs longer than 5 minutes stops holding the queue.
- Docker cluster examples (`deploy/docker/compose/cluster/`): complete compose files for a cluster node per GPU kind (CPU, NVIDIA, AMD, Intel) with `SMART_TRANSCODE_CLUSTER=1`, a pinned release tag and comments on every cluster line; a worked two-node example (`node-a.yml`, `node-b.yml`); a shared-media example that mounts one NFS share at the same path on every node; and a README with the exact steps: start, create the cluster, join code, join, root folder mapping, verify, leave, and the upgrade order (one node at a time, settings owner last, every node on the same release).
- Clustering documentation: step-by-step setup for each kind of install (Linux package with `cluster-setup.sh`, Docker Compose with the worked two-node example, Unraid, Podman, and by hand), node addresses (Docker bridge networking, firewall, allowed host names, reverse proxies), root folder mapping in Settings > Nodes > Root folders, and how to change a node's address. The Docker upgrade steps use `upgrade_cli enter` on nodes that run 1.10 or later. The Docker, Unraid, Podman, Linux and Upgrading pages link to it.
- Web site Leaderboard: the overall submission limits (600 an hour, 500 first submissions a day) carry over a restart of the Leaderboard service. Only the times of accepted submissions are kept for this, never an address; the per-address limits are still kept in memory only.
- Installer (`install_linux_service.sh`): when the check after an install or upgrade cannot reach the app, the warning names what the last try got (for example "Connection refused" or "HTTP 500").
- Queue details: the log lines of each file (the last 200 lines of up to 500 files) are kept across a restart. They are saved every few seconds and at shutdown to their own small database, `queue_logs.db` in the data folder, which never holds more than those 500 files.
- Scan Status records the runs of the Sonarr / Radarr / Lidarr tagging job (one run from its start or resume to its end: done, cancelled or failed, with the items tagged, already tagged and errors) and of their webhook events (one run per event handled, with the app, the event and how many files it named; Test and ignored events are not recorded). Both rows were listed before but never showed a run.
- GPU self-test errors: a failed size class showed only one line of ffmpeg's output, often its closing "Conversion failed!". It now shows the line that names the cause (for example "Error initializing the encoder: invalid video parameters"), and Details under it (Settings > Video, closed by default) shows the exact ffmpeg command the test ran and the last 20 lines of ffmpeg's output, ready to copy. The support report includes them (folder paths hidden), and transcode.log records them once for each failed class. Results stored before 1.11 have no Details until the test runs again.
- Settings > Nodes: Edit name and addresses on this node's row (users with the Users and security permission) changes this node's name and the addresses the other nodes reach it at, after it has created or joined a cluster; the node then tells the other members. Before, this needed the API route `PUT /api/cluster/nodes/<node id>`.

### Bug fixes

- Cluster upgrade helper: `upgrade_cli status` on a node that created or joined a cluster on 1.10 and had not restarted since said "last start recorded: none (the app is older than 1.10)", and the installer's `--upgrade --cluster` then treated the node as a 1.09 node (it watched the queues instead of asking the node to stop taking work). The node's own release is now read from its member record in that case.
- AMD VA-API and Intel Quick Sync: the first file after a start (or after a driver or ffmpeg change) was converted on the CPU (libx265) because the GPU self-test it started had not finished. It now waits for the test and uses the GPU when the test passes.
- Settings > Root Folders, Music folders: the figures count the audio files (a folder of FLAC and MP3 showed only the size of its few video files). Current is all its media files, Total Size the same files before audio conversion, Eligible is the files with lossless audio, and Saved is what audio conversions saved.
- Settings > Root Folders: files deleted or renamed outside the app kept counting in Total Size and Eligible, and a converted file dropped out of Total Size until the next scan. Total Size and Current now count the same files, the files the scans found: Current at their size now, Total Size at their size before conversion (Current plus Saved), so Saved is the difference between the two.
- Settings > Root Folders: Eligible counted files that had come out larger with the same codec and QP, and files already converted. It now counts what the Video tab offers for conversion with the current settings.
- Savings: a folder whose files were all deleted no longer shows the old totals from the history.
- The Root Folders help text lists the Music type.
- History details of a file stopped before its conversion started (Damaged source, name already taken, subtitles that could not be prepared, stopped, replaced while queued) listed an encoder such as libx265 (CPU) and a GPU check. They now say Encoder: not encoded, also for entries recorded before 1.11.
- Scans read the file bitrate from a field ffprobe does not write, so it was always worked out from the file size. They now read ffprobe's bitrate; for MKV, MP4, MOV, TS, AVI, WMV, FLV and MPEG files the figure is the same, so no skip decision changes.
- Settings > Video: the first load of the encoder list could take several seconds (3.4 s on an AMD test host), because every request ran ffmpeg and lspci again and the first one also queried each GPU. The GPUs are now read once in the background at startup and kept until Re-detect or the next queue start.
- The installer refuses to run from inside the install folder, and changes nothing. A package unpacked in /opt landed in /opt/smart-transcode itself, and the installer deleted the program it was about to copy ("cp: cannot stat '/opt/smart-transcode/backend/app'"), which also left an existing install without its program. The same check covers the package and the install folder meeting through a symbolic link or one being inside the other. The program is now copied under a temporary name first, so a failed copy leaves the installed program in place. The install instructions say to unpack the package in your home folder or /tmp. Already hit it: unpack the package again in your home folder and run sudo ./install.sh from there (choose Upgrade if it was installed before); the settings and database in /var/lib/smart-transcode are not affected.
- Try again: Undo was lost when the app restarted, and did not put back the Sonarr, Radarr or Lidarr tags the reset changed. The snapshot is now also kept in the database for its ten minutes (deleted when it is used or expires), and Undo reverses the tag changes: a failed tag that was taken off is added again, or its removal is cancelled while it still waits, and an already-efficient tag the reset added is taken off. API: the undo answer has `tags.queued`.
- Intel Quick Sync: 1080p and H.264 self-tests no longer fail because frames stay on the GPU; files that fell back to the CPU use the GPU after the self-test is run again. A GPU decode on Intel kept the decoded frames on the GPU, and every step after it that runs on the CPU failed ("Impossible to convert between the formats"): the frame padding of 1080p and other sizes, downscaling, deinterlacing, and the pixel format setting of H.264. Intel now decodes on the GPU only when the frames go to the encoder unchanged; otherwise the source is decoded on the CPU and the GPU still encodes, and History says why. Self-test results from earlier versions no longer count on Intel, so the self-test runs again by itself before the next file is converted; AMD and NVIDIA results are kept.

### Known issues

- Intel Quick Sync: the fix above is not verified on real Intel hardware until the retest (Intel test kit 1.1). The new commands are checked by automated tests and match the commands that passed on an Intel Iris Xe laptop in Intel test kit 1.0.
- Clustering is experimental. Every node of a cluster must run the same release. Upgrade the members one at a time and the settings owner last. Do not change settings until every node runs the new release.
- The Cluster Upgrade button is on nodes that run 1.11. A node on 1.10 has no button, so the upgrade from 1.10 to 1.11 uses the installer option or the upgrade commands in the clustering documentation.
- Cluster upgrades from 1.09: a 1.09 node has no upgrade mode. While the installer waits for it, the node keeps taking cluster jobs, and a file that starts just before the stop is converted again after the upgrade. Its cluster jobs go to the other nodes within about 2.5 minutes, and no retry is counted.
- Clustering: the Damaged source files setting is not sent to other nodes while any node runs 1.09. Once no node runs 1.09, the settings owner's value is sent to all of them.
- The cluster setup script and the Docker cluster examples are checked by automated tests only. They have not been run across several real hosts or with GPUs on several nodes, and a cluster on Unraid or with Podman has not been tested.
- The Queue tab shows at most 5,000 cluster jobs.
- Don't ask again (adding files to a queue) is kept on the node where it was chosen, like user accounts. It is not sent to the other nodes of a cluster.
- Clustering: the decode errors recorded for a file stay in the History details of the node that converted it. On other nodes, Converted with decode errors does not list the file, and Replace damaged files... does not offer it.
- Replace of files converted with decode errors, including the rescan it asks Sonarr or Radarr for first, is tested against fake Sonarr and Radarr servers only, not against real Sonarr or Radarr.
- The subtitle picker chooses embedded subtitle tracks only. Sidecar .srt files follow the subtitle drop setting as before, and files sent to the cluster carry no choice.
- One video queue runs at a time, on the GPU it started with. Files added while it runs join it, so one queue is not spread over several GPUs.
- The damaged source check does not look at audio files or Lidarr libraries yet.
- There is no automatic replace from Automation. Replace with Sonarr or Radarr runs only when you start it, for one file or with Replace damaged files...
- The blocklist choice is offered only when the app's history has a matching download. The match is best effort.

## 1.10 - 2026-12-15

### New features

- Queue tab: every waiting file has a checkbox. Tick files, then move them to the top, up, down or the end of the queue; pause or resume them; change their quality profile; or remove them from the queue. Select all picks the waiting files shown and never a converting file. The same actions work for video, audio and cluster jobs.
- Changing the profile of a converting file, or removing one, asks first and then stops the conversion. A changed file starts again from 0% with its new profile. The original file is not changed.
- Automation setting "After a file is removed from the queue": a removed file is held back (not queued again by automation) until you queue it yourself, or automation may queue it again at its next run.
- Clustering: cluster jobs take the same queue actions, and cluster order is the same on every node. Each node chooses whether its own queue or the cluster jobs run first. The setting can change only while one of the two queues is empty.
- Cluster upgrades: `sudo ./install.sh --upgrade --cluster` upgrades a cluster member safely (from the source folder: `sudo bash install_linux_service.sh --upgrade --cluster`). It checks the cluster and shows what the node has in flight. It asks whether to upgrade now (files converting go back to the top of the queue and cluster jobs go back to the cluster), to finish the current files first (the default), or to finish the node's whole queue first. It keeps the node key and the cluster data, saves a copy of the cluster folder, and checks that the node rejoins the cluster on the new release. If the node does not rejoin, it hands the node's cluster work back to the other nodes and prints the rollback command.
- Cluster upgrade options: `--in-flight=now|current|queue` chooses the mode without a question, and `--in-flight-timeout=MIN` upgrades now when the wait runs out. With `-y` and no `--in-flight`, the mode is `now`. Without a terminal and without `-y`, the installer changes nothing and asks for `--in-flight`.
- Docker: the same upgrade steps run with `python -m app.cluster.upgrade_cli` in the container. See Upgrading a cluster in the clustering documentation.
- Damaged source check: a video file with decode errors throughout is found before it is converted, from the interlacing sample that already runs (no extra decode), and again while it converts. The conversion stops early with the status Damaged source. The original file is not changed.
- Damaged source files (Settings > Video): Stop damaged files (the default) stops such files, Warn only converts them and records what was found in the History details, and Off does no check. Every node of a cluster uses the same setting.
- Replace with Sonarr or Radarr: in the History details of a Damaged source file that Sonarr or Radarr holds, the file is deleted through the app and a replacement is searched for. The release can be blocklisted too, when the app's history has a matching download. Managers and admins can use it.

### Enhancements

- The profiles section above the queue is gone. Pick a profile with Change profile... for the files you tick; the queue settings stay the default.
- Every node warns when nodes run different releases, and shows when a node is preparing for an upgrade.
- A node refuses to join a cluster node that runs a different release.
- A node on an older release stops taking new cluster jobs while a newer release runs in the cluster.
- A node that cannot apply changes from another node says so (warning and log) instead of falling behind silently.
- While the page loads, the summary, folder tree and tabs show a loading state. A slow load says so, and a failed load offers Retry, instead of showing "Select a folder to begin." too early.
- A page that loads slowly sends a short report to the server, which writes it to diagnostics.log with a snapshot of the machine's load, disk and busiest processes. Stuck-request reports carry the same snapshot.
- scanner.log is rotated like transcode.log (50 MiB, 3 backups).

### Bug fixes

- Login page: the skin recovery link sits inside the login card and shows only when this browser has a custom skin chosen.
- Removing a node's convert role while it converted a cluster job left the conversion running while another node started the same file. The conversion is now stopped.
- After an upgrade, a node kept the change-capture triggers of the old release, so settings and columns that a newer release shares were not sent to the other nodes. The triggers are rebuilt at the first start on the new release, and the node record shows the release the node runs.
- Submit to Leaderboard: automatic updates work per root folder. With automatic updates on for one root folder, the dialog for another root folder no longer shows the first one's settings: its header, Send now, the automatic updates switch, Remove my entry and Copy code all act on the root folder selected in the Savings Explorer. Each root folder keeps its own automatic update, schedule and last result. An automatic update that was on before the upgrade stays on, with the same schedule and the same previous totals.
- Clustering: cancelling a cluster job from another node now stops the job on the node that is running it.
- A file that is requeued after a conversion window closes keeps its place in the queue.

### Known issues

- Clustering is experimental. Every node of a cluster must run the same release. Upgrade the members one at a time and the settings owner last. Do not change settings until every node runs 1.10.
- Cluster upgrades from 1.09: a 1.09 node has no upgrade mode. While the installer waits for it, the node keeps taking cluster jobs, and a file that starts just before the stop is converted again after the upgrade. Its cluster jobs go to the other nodes within about 2.5 minutes, and no retry is counted.
- The Cluster Upgrade button is planned for 1.11. Until then, use the installer option or the upgrade commands in the clustering documentation.
- Clustering: the Damaged source files setting is not sent to other nodes while any node runs 1.09. Once every node runs 1.10, the settings owner's value is sent to all of them.
- The Queue tab shows at most 5,000 cluster jobs.
- The damaged source check does not look at audio files or Lidarr libraries yet. Planned for 1.11.
- Replace with Sonarr or Radarr works one file at a time from the History details. Automatic replace from Automation and bulk replace are planned for 1.11.
- There is no convert anyway for a Damaged source file. Set Damaged source files to Warn only and use Try Again. A per-file option is planned for 1.11.
- The blocklist choice is offered only when the app's history has a matching download. The match is best effort.

## 1.09 - 2026-12-14

### New features

- Clustering (experimental, off by default): several installs can share one library, settings, history and job queue. It runs only when the environment variable SMART_TRANSCODE_CLUSTER is set to 1. The page is in the documentation under Clustering.
- Cluster ownership: the settings owner can hand ownership to another node and then leave the cluster. If the owner is lost, a member can be promoted to owner by hand. The owner can remove a node by force.
- Cluster notices (leave, join and remove) are retried until the other node receives them.

### Enhancements

- Optional cluster packages: cryptography and noiseprotocol are installed from backend/requirements-cluster.txt. The installer, upgrade and restore print a warning if they fail, and the install continues. The Docker image installs both files. The Nodes tab says "Clustering needs the cluster packages; see the log" when clustering is on and the packages are missing.
- AMD integrated graphics that cannot decode on the GPU are shown in Settings > Video, and the support report lists each AMD device with its decode block status.

### Bug fixes

- AMD integrated graphics: hardware decoding could hang the GPU until the computer was restarted. From 1.09, video is decoded on the CPU on these GPUs, and the GPU still encodes. The affected chips are AMD integrated GPUs whose video engine reports VCN 3.1.x or 4.0.2: Raphael, Dragon Range, Granite Ridge, Rembrandt, Mendocino, Phoenix and Hawk Point (Ryzen 6000 to 9000 series APUs and related chips). The Decode video on GPU setting has no effect on them. A chip whose model cannot be read is also decoded on the CPU. Discrete AMD, NVIDIA and Intel GPUs are not changed, and neither are other AMD integrated GPUs. There is no setting, environment variable or override in 1.09 that turns GPU decoding back on for the affected chips.
- The GPU output check could fail a grainy but correct file, which then counted toward the GPU failure limit and was converted on the CPU. The check now compares the edges after averaging them, so film grain is not read as damage.
- The GPU output check compared too little of each picture, so corrupt GPU output could replace the original file. It now compares the whole picture at nine sample points. A file that fails is not replaced.
- A cover-art-only MP3 in the video queue no longer fails the whole request with HTTP 400. Audio files are listed as skipped with "No video stream", and the other files in the request are queued.

### Known issues

- Clustering is experimental. Its known limits are:
  - There is no automatic owner failover. If the settings owner is lost, a member must be promoted by hand, and owner-only actions are refused until then.
  - Promote a member to settings owner only when the old owner is really down (its host has failed or is switched off for good). If the old owner is only cut off from the promoting node, both sides can act as owner until the sides reconnect: each side has at most one owner, and after the reconnect only the new owner remains. The old owner steps down and its changes are merged per setting, last change wins, so its changes can be replaced by later ones.
  - With two members, the scan role moves only by hand. A third member enables automatic scan takeover.
  - Restoring an older database into a running cluster is not supported. Remove the node (reset) and join it again instead.
  - Any member can change node roles and the automation switch on its Nodes tab. Only the scan roles are limited to the settings owner.
  - A removed node that is offline keeps believing it is a member until it receives the reset order, which can take up to an hour after it comes back. Its backup is in the data folder under cluster/backups/ on that node.
  - Members that never synced are not dropped automatically. A node that leaves keeps its data.
  - Only video is sent to the cluster. Audio conversion stays on the node that started it.
  - Clocks must be within a minute of each other. Requests are refused beyond five minutes.
  - IPv6 addresses are not supported.
  - A folder not mounted on a node is not shown on that node.
  - User accounts, subtitle tracks, track rules and status archives are kept separately on each node.
  - Settings changed by an owner that was cut off are merged setting by setting after a promotion.
  - During a network partition each side works from its own view, so the same file can be converted on both sides.
- AMD integrated graphics (VCN 3.1.x and 4.0.2: Raphael, Dragon Range, Granite Ridge, Rembrandt, Mendocino, Phoenix, Hawk Point): the Linux amdgpu driver can hang the video engine while decoding. Its GPU reset can then fail, the GPU stays unusable until the computer is restarted, and a restart can hang too. Releases up to and including 1.08 decode on the GPU on these chips and have no protection. The decode block stays until the driver is repaired; upstream report drm/amd#6292. Only Raphael was reproduced. The other families share the same video engine. Encoding is not proven safe, and a hang caused by encoding alone has not been ruled out, though no report found points to one. Driver detection and an override are planned for a later release.
- AV1 and VP9 on a GPU are untested: no hardware with AV1 or VP9 encoders was available. Software AV1 and VP9 were tested on short clips only, and they are much slower than HEVC on real libraries.
- Plex, Jellyfin and Emby are not tested against real servers in this release.
- Home Assistant is tested against a local test server only, not a real Home Assistant.
- The Unraid template, its documentation, and the Unraid paths for skins and components have not been run on an Unraid server.
- Intel Quick Sync is on by default and has not been tested by the maintainer on Intel hardware. Reports from Intel systems are welcome, working or not: attach the support report and the History details of a failed file.

## 1.08 - 2026-12-10

### New features

- Filter bar: Video, Audio and History show only the filters in use, each with an x to remove it. The Filter button lists every filter on the tab, and Clear all resets them.
- Compact folders (Settings > General > Appearance, on by default): flat folder and file rows with thin lines, so more fits on screen. The choice is kept in each browser.
- Light and Dark: the page follows the device by default. Settings > General > Appearance sets Light or Dark for one browser.
- Skins: a skin changes colours, fonts and spacing. Copy a skin folder into the data folder (Docker: /config/skins) or upload a zip in Settings. Two samples ship with the app. Add ?skin=none to the address to open the page without a skin.
- Queue details: click a row on the Queue tab for the file's full paths and its last log lines.
- Queue columns: Queue > Columns chooses which columns show and their order. The default is Folder, File, Progress, Status and Time.
- Scan Status (Settings > General): every background scan and job, with its last and next run, how long it took, a Run now button, and the results of its last 20 runs.
- Submit to Leaderboard: Export in the Savings Explorer is now Submit to Leaderboard. It shows exactly what would be sent and sends only after you press Yes. Automatic updates every 72 hours are optional, and they send only when the savings changed.
- Setup wizard: a fresh install opens a short wizard for sign-in, root folders, a quality choice and integrations. Skip it at any time, and run it again from Settings > General. An upgrade never shows it.
- Components (Settings > General): optional helper tools, with their status and install help. The first is MKVToolNix (mkvmerge), which copies WebVTT subtitles exactly. The app never installs packages itself.
- Home Assistant notifications: a webhook trigger, or the REST API with a long-lived access token. Each message fires an event named smart_transcode.
- Sidecar subtitles: .srt files beside a video (such as Movie.en.srt or Movie.en.forced.srt) are merged into the converted file as subtitle tracks. A conversion profile can turn this off.
- Unnamed tracks: before files are queued, each subtitle or audio track with no name or language can be marked Keep, Drop or Undecided (kept), with a language, and the choice can be saved for the folder. Saved rules are listed in Settings > Video.
- New output codecs: VP9, and AV1 marked experimental. Profiles can also convert VP9 files, which stay skipped as efficient unless a profile turns this on.
- GPU device check: each VA-API and Quick Sync device is opened once with ffmpeg. Settings > Video and the support report show whether it opened, and what to try if it did not.
- Optional GPU driver packages: in Docker, SMART_TRANSCODE_EXTRA_PACKAGES installs the listed Debian driver packages when the container starts. Nothing is installed unless it is set.
- Try again for a folder: the folder menu on the Video tab offers Try again for failed, skipped or both results under that folder, after the same confirmation. Nothing is queued.
- Undo for Try again: for about a minute after a reset, Undo puts back the results it cleared, exactly as they were. Undo is refused for files that were queued, changed or converted since, and the message says how many.

### Enhancements

- Upgrade note: the name search matches the file name only. Tick Include path to match the folders below the root folder; the root folder names never match.
- Upgrade note: sidecar .srt merging is on by default, and a sidecar is deleted only after the converted file is checked. Turn it off in a profile if you keep your sidecars.
- Upgrade note: an unknown target codec in the API or a profile is refused instead of being read as HEVC. Names are hevc, h264, av1, vp9 and h266, and the older names still work.
- Upgrade note: the Leaderboard refuses a folder whose files or space went down unless you confirm a reset. The app asks first.
- Leaderboard entries are verified: a new or jumping entry is listed as Unverified, without a rank, until a second reading 72 hours later agrees. Each entry shows a short history and a 30-day trend.
- Leaderboard: each install gets a token with its first accepted submission, so only that app can update or remove its entry. Copy code remains for an installation without internet and no longer offers removal codes.
- Try again: the confirmation shows the counts by reason and what is left alone, and the button names the number of results. The behaviour is unchanged.
- Queue: the table no longer scrolls sideways. Long names are cut short, with the full path in the tooltip.
- Path mapping suggestions are complete proposals: one click adds the whole set, and the list stays open until you press Done.
- When tagging is switched on in Sonarr, Radarr or Lidarr, the app asks Tag existing items now?, which opens the existing preview.
- Allowed host names are checked when you press Add. A name that is not valid is not listed, and the message says why.
- Settings > Security no longer shows the Locked out? steps. The Passwords page still has them.
- Tabs look the same: surfaces that do the same job use the same colours on every tab, and the loading cover matches the panel.
- The last and next scan times of each root folder moved from the Root Folders table to Scan Status.
- The installer waits up to about a minute for the app to start, and a proxy setting no longer hides a running app.

### Bug fixes

- An invalid allowed host name was listed when added and refused only on Save. It is now refused when added.
- The name search matched words in the root folder names. It no longer does.
- A followed symlink and its target, both in the library, were listed and counted twice. The target is converted and replaced, and the link is kept.
- A skipped file whose profile converts regardless of savings can be ticked and run again. Its original skip reason is still shown.
- A green-bar warning written for some H.264 1080p files was a false alarm. It is no longer written.
- The Savings Explorer header keeps its buttons on one line at 1920 by 1080, so the page no longer scrolls there.
- A root folder removed from the app is no longer sent to the Leaderboard, and its automatic updates stop. Its entry stays on the Leaderboard.
- The installer printed "Could not reach the Audio API on port 3399" even when the app was working, because a proxy setting answered for 127.0.0.1. The installer now bypasses proxies.
- Tabs used different transparency for the same surface, and some tokens were used but never defined. They now match.
- The Integrations primary button used white text on mint, which was hard to read. It now uses dark text.
- VP9 files are skipped on a manual start too when Convert VP9 files too is off, as the scan marks them. Before, a manual start converted them.
- Phone videos with rotation metadata were planned and checked at their stored size, so the AMD GPU output check failed on them and counted toward the GPU failure limit. They are now planned and checked at their displayed size, and a size-check mismatch on such a file no longer counts as a GPU failure. History shows the displayed size, with the stored size in the details.
- A loudness-normalized file is no longer replaced when its result misses the target by more than 1 LU. The original is kept, and the job says Loudness target missed, with the measured and wanted level.
- Very peaky material is converted and marked "Reached the loudest level the peak limit allows" when the peak limit stops it short of the target.
- Loudness normalization keeps the 5.1 channel layout, and the result is checked. Before, multichannel output lost its layout, including AAC output without loudness normalization. A 5.1(side) file is remapped to 5.1.
- A short clip whose audio ran longer than its picture failed the GPU output check and counted toward the GPU failure limit. The check now samples inside the video's own length, and a clip too short to check is skipped, not failed.
- A loudness-normalized file whose true peak goes more than 0.5 dB over the peak limit is refused. The original stays, and the job says Peak limit exceeded with the measured peak. Before, such a file was replaced.
- Audio-only files, and files whose only picture is cover art, are refused by the video queue with the reason No video stream. They end as skipped, not failed after three crashes.

### Known issues

- AV1 and VP9 on a GPU are untested: no hardware with AV1 or VP9 encoders was available. The VA-API and Quick Sync paths have not run on a real GPU, and their quality settings are not compared with HEVC. Software AV1 and VP9 were tested on short clips only, and they are much slower than HEVC on real libraries. On the AMD test host, AV1 fell back to the CPU, and the reason was logged.
- Quick Sync is on by default and the maintainer has not tested it on Intel hardware. Its device check has not been seen on Intel either. After three failed output checks its encoder turns off, and Settings > Video shows a warning. Reports from Intel systems are welcome, working or not: attach the support report and the History details of a failed file.
- The Intel driver from SMART_TRANSCODE_EXTRA_PACKAGES has not run on Intel hardware, so whether it loads is unknown. It needs network access at start, and a read-only container root is not supported.
- Home Assistant is tested against a local test server only, not a real Home Assistant. A reverse-proxy path prefix is not tested, and redirects are refused.
- Plex, Jellyfin and Emby are not tested against real servers in this release. Library choices were checked with test doubles, and Jellyfin only through the test server. The media-server refresh was left off on the desktop01 test apps, so it was not exercised there. That is test setup, not product behaviour.
- The Unraid template, its documentation, and the Unraid paths for skins and components have not been run on an Unraid server.
- Safari, Firefox and screen readers are not tested. The light colours are checked by automated contrast tests only, and not on a phone.
- Queue log lines are kept in memory: the last 200 lines for each of up to 500 files. A restart clears them. For audio, the output path shows the source name, because the container is chosen when the file starts.
- With every queue column chosen on a phone, the text is cut short. Phones now show Folder and Time by default.
- Scan Status: a Run now on a folder scan was tested on desktop01 with copies of real files, but not while a conversion was running. Sonarr, Radarr and Lidarr tagging and webhook scans are listed, but their runs are not yet recorded.
- Skins: a user without the Settings permission was not tested, and the Docker /config/skins folder has not been tested in a real container. The shipped compact example skin cannot be uploaded as it is, because its skin.json has no id; the upload is refused with a message. Upload, listing and deletion of a skin with an id worked on desktop01. The page with ?skin=none was not checked visually.
- Sidecar merge and unnamed subtitle rules were tested on desktop01 with copies of real files and generated subtitles, not on a real library. Name search was tested with generated files only. A sidecar in a language the subtitle drop removes stays beside the video.
- A folder rule saved from the queue review also applies to the file being queued; there is no one-off choice. Audio unnamed tracks are tested with generated files only.
- Lossy audio encoders (AAC, Opus, AC-3) can push the true peak above the peak limit on some very peaky material, even after loudness normalization. Such files keep the original and show Peak limit exceeded.
- A true peak of +4.8 dBTP was seen once in testing and not reproduced; the check now refuses it.
- The Loudness target missed path has not been run on real files: no input that misses the target without the peak limit was found.
- The GPU output check can report a false failure on very grainy video. Its bottom-rows check reads film grain as damage, so the file counts toward the GPU failure limit and is converted on the CPU. Seen once in desktop01 testing; not fixed in 1.08.
- A cover-art-only MP3 sent to the video queue is refused with an error (HTTP 400) instead of being listed as skipped with No video stream. The whole request is refused, so no other file in it is queued either. Video files without a video stream are skipped as described.
- The symlink fix was tested on desktop01 with a copied file and a relative link, and with unit tests and fixtures. It was not run through a real Sonarr or Radarr library.
- Leaderboard limits: the checks make faking a result slower and easier to see, but they cannot stop it. The signing key is in the app's source, so a script can sign codes. The limits are design choices, not measured on real libraries, and entries from before 1.08 start Unverified.
- Leaderboard entries can be updated or removed in the app only while the root folder is still in the app. Turning automatic updates off keeps the entry.
- The setup wizard's root folder step is tested in the backend only, and its quality choice changes only the Default Conversion Profile.
- Components: the Docker image does not include mkvmerge. Put a static copy in /config/components/bin to use it. Not tested in a container.
- The installer's Audio API fix was tested on desktop01 for an upgrade from 1.07, but not on a clean install, and the proxy case was not run.
- Light and Dark: the dark look was compared by computed style and contrast checks, not by screenshot comparison.
- The AMD device check passed on desktop01 for both devices. The wording for Intel and NVIDIA device failures has not been seen on hardware.
- Opt-in driver packages: whether an installed driver works through the bundled libva is not proven, and a container that is recreated downloads the packages again.
- Interlaced video is tested on NVIDIA NVENC only. The AMD, Intel and AMF routes use the same software deinterlacing, and their command lines are checked by tests only.
- The interlace picture check can report sharp, fast-moving synthetic test patterns as interlaced, so they are deinterlaced. Real video is expected to be fine; no real file was used for this check.
- Telecined film is deinterlaced on every frame, which softens clean frames too. Double frame rate makes files bigger, and some may then be skipped.
- Subtitle tracks are filled in quietly for existing libraries, which can take a long time. Subtitle drop was tested on desktop01 with a copy of a real file, not on a real library.
- Try again and Sonarr, Radarr and Lidarr tag removal have not been proven on a real install, and the webhook login has not been tested against each real app.
- GPU reset detection reads the error text of the AMD driver. The text for Intel and NVIDIA has not been seen on hardware.
- Some frame sizes use the CPU on Intel, AMD and AMF, and the reason is recorded in History. Choosing one of several NVIDIA or Intel GPUs is untested on real hardware.
- If the app stops during a conversion and the original was moved, startup recovery may leave a duplicate beside the moved file. No data is lost. Stopping during the final replace step is not tested.
- Conversions in the bare-metal (non-Docker) app on a real library are not tested.
- Undo for Try again works only until the app restarts: its saved results are kept in memory. It does not restore Sonarr, Radarr or Lidarr tags that a reset removed.
- Very peaky material may stop short of the loudness target. Such files are converted and marked "Reached the loudest level the peak limit allows".
- Loudness normalization on real files: before this fix, the desktop01 outputs landed 3 to 6 LU off the -16 LUFS target and were still reported as successful, and a 5.1 output lost its layout. The fix is verified on generated clips only until the desktop01 rerun on real files.
- The Leaderboard's rate limit is kept in memory, so a restart of the Leaderboard service resets the per-address and global counts.
- The fixes for the short-clip GPU check, the peak limit and the audio-only refusal were verified on desktop01. The Loudness target missed path has not been triggered on real files.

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
