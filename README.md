# SoundSetup

SoundSetup, by JC Fries Studio, is a Windows app that turns a stereo microphone (for example a Realtek laptop microphone) into one clear mono channel, so every app hears all of your voice. It adds a voice equalizer and a compressor, and works fully with NVDA, JAWS and Narrator.

SoundSetup was called MicTune before version 1.7.3.9, and Mono Mic before version 1.2.0.

## Download

Get the newest version from the [Releases page](https://github.com/JC-Fries-Studio/SoundSetup/releases):

- `MicTune-<version>-Setup.exe`: the installer. Recommended.
- `MicTune-<version>-portable.zip`: no install.

SoundSetup is not code-signed, so Windows SmartScreen may say "Windows protected your PC". Choose More info, then Run anyway.

SoundSetup 1.6.0 and later include their own .NET runtime (no separate install). Since 1.6.0 it does not use Equalizer APO: mono in every app comes from SoundSetup's own microphone filter (`apo/MicTuneAPO.cpp`, experimental, install it with Alt+J), and the virtual cable method also works. The Read me first file (`publish/README.txt`) has every step and shortcut.

## Features

- Mono from a stereo microphone: mix both, left only, right only, fix cancelling channels, or Best quality, which measures and aligns the two channels.
- Equalizer and compressor in SoundSetup's own Equalizer APO plugin, with presets and a settings window.
- S-boost (1.2.3 adds the screen and presets; Virtual cable and Test mirror it): the plugin lifts the "s" band only while an "s" is heard, for a weak or muffled "s".
- Voice clean-up, also in C for the future Windows audio plugin (`plugin/mm_voice.h`, checked against the C# code by `tests-linux/voice_test.c`) (1.3.0, Virtual cable method): high-pass, de-click, noise reduction, noise gate and a final limiter, with presets Off, Light, Voice, Strong noise and Custom (Alt+L, and Alt+Z for every value). The code is `src/VoiceClean.cs`.
- Turn mono on and off with Ctrl+Alt+M while the SoundSetup window is focused (not system-wide since 1.6.1), with a beep.
- Does not start with Windows (start it yourself when you want it).
- Automatic updates from this repository's GitHub Releases, checked with SHA-256.

## S-boost

The s-boost lives in the plugin (`plugin/mm_sibilance.h`), between the equalizer and the compressor. It compares
the energy around the s band with the low band of the voice and adds the s band back, louder, only while an "s"
stands out. A gate keeps quiet hiss from being boosted. It is on by default (6 dB at 6000 Hz, sensitivity -18 dB,
release 35 ms) and is tuned with these DWORD values in `HKLM\SOFTWARE\JCFriesStudio\MicTune\Sound`
(1.2.3 sets them from its Equalizer window, Alt+E, and the "Fix weak S" list in the main window; edit them by hand only for fine tuning):

- `SBoostOn`: 1 on, 0 off.
- `SBoost`: most boost in tenths of a dB plus 100000 (100060 = 6.0 dB; 0 to 12 dB).
- `SBoostFreq`: middle of the s band in Hz, 3000 to 10000 (6000 default).
- `SBoostSens`: sensitivity in tenths of a dB plus 100000; how far the s band must stand out (99820 = -18.0 dB default; lower hears a weaker s, down to -22; up to -2).
- `SBoostRelease`: release in ms, 5 to 100 (35 default).

The plugin's `Live` key also reports `SBoostOn`, `SBoost` and `SBoostNow` (the boost happening right now).

## Building

The release is built on Linux with the .NET 10 SDK, MinGW-w64 and NSIS:

```
./build-release.sh
```

This runs the tests, builds `MicTune.exe`, the Equalizer APO plugin and the installer, and writes the zips and the checksum file to `out/`.

See [docs/RELEASING.md](docs/RELEASING.md) for how to publish a release so that SoundSetup's auto-update finds it.

## Layout

- `README.md`: this file.
- `LICENSE`: the MicTune License. `NOTICE.txt` and `LICENSES.txt`: the third-party notices.
- `build-release.sh`: the Linux script that builds the app, the installer and the zips.
- `docs/`: guides (shortcut keys, voice clean-up, releasing).
- `releases/`: release notes for every version.

## Plugin DLL

SoundSetup 1.7.3.0 and later do not build or ship a separate plugin DLL: the app does the voice clean-up itself, so `./build-release.sh` needs no MinGW-w64.

## License

Copyright (c) 2026 JC Fries Studio. All rights reserved. See [LICENSE](LICENSE). Third-party notices: `LICENSES.txt`.

Credits to JC Fries Studio.

## 1.4.0: own mic filter (experimental) and license

- `apo/` holds `MicTuneAPO.cpp`, the experimental audio processing object that runs the voice clean-up inside Windows. Build it with `apo/build-apo.sh` (Zig, plus Microsoft's three APO headers, see the script).
- `src/OwnApo.cs` installs and removes it. The install and the rollback have not been run on Windows.
- License: the MicTune License (`LICENSE`, `COPYING.txt`, `NOTICE.txt`). Free to download and use; not open source: no selling, sharing, changing or reverse engineering.
