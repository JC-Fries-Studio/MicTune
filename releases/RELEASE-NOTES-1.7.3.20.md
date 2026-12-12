# SoundSetup 1.7.3.20

## The Setup file carries the app's name

- `installer/MicTune.nsi` default `OUTFILE` is `SoundSetup-${VERSION}-Setup.exe`.
- `build-release.sh` writes `SoundSetup-$V-Setup.exe` and `SoundSetup-$V-Setup.exe.sha256`, and puts that file in
  `SoundSetup-$V-Setup.zip`. Nothing is written under the MicTune name any more.
- `Updater.PickSetup` prefers an asset whose name starts with `SoundSetup-` and falls back to one starting with
  `MicTune-`, so a release that still carries the old name (and an install from before this change) can update once
  more. `PickChecksum` follows whichever Setup was picked, so the checksum file keeps matching the installer.
- `docs/RELEASING.md` names the new files.

This build also carries 1.7.3.17 (the clean-install fix), 1.7.3.18/1.7.3.19 (silent logon start, and the status line
said once when the window is opened), and the 1.7.3.15 folder move.
