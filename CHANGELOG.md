# Changelog

All notable changes to Smart Transcode, newest first. Entries are a high-level overview; the documentation has the details.

Website, downloads and documentation: https://smart-transcode.aarondyck.ca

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
