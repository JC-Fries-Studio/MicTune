# MicTune 1.7.3.4

Licence-notice release. The sound and the app are the same as 1.7.3.3.

## NVDA controller client: where its source is

- `nvdaControllerClient.dll` is NV Access's 2026.3.2 build, LGPL 2.1, shipped unmodified next to `MicTune.exe`. The notices named the DLL and its licence but never said where its corresponding source is.
- `LICENSES.txt` and section 6 of `NOTICE.txt` now say it: the NVDA source at tag `release-2026.3.2`, https://github.com/nvaccess/nvda/tree/release-2026.3.2 , which builds the DLL from its `nvdaHelper/client` folder. Both also say that a copy of that source is attached to the release.
- That copy is `nvda-release-2026.3.2-source.tar.gz`, 58,774,573 bytes, sha256 `4db205fedd52b9305cfc4d1a7daf60906256f7af83406ffa368afde91e1c149a`. It was taken from https://github.com/nvaccess/nvda/archive/refs/tags/release-2026.3.2.tar.gz and unpacks to `nvda-release-2026.3.2/`, which holds `nvdaHelper/client/client.cpp`, `nvdaControllerClient.def` and `sconscript`.

## Version lines

- `LICENSES.txt`, `NOTICE.txt`, `README.txt`, the shortcut-keys list, the diagnose script and the installer now say 1.7.3.4, and `build-release.sh` builds 1.7.3.4.

## Not changed

- The app, the sound, the filter DLL, the About window and the installer behave exactly as in 1.7.3.3. Only notice text and version lines changed.
