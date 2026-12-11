# MicTune 1.7.3.2

Licence, naming and documentation release. The sound is the same as 1.7.2.2.

This build carries the About screen: Contact developer opens the issues page, and Send feedback or make a request opens a small window inside the app and sends the message straight to JC Fries Studio, with no account and no mail program. There is no mail address in the app and no placeholder for one. The rest is the same as the 1.7.3.1 built just before it, which was the 1.7.3.0 prepared before that under a new number: an earlier 1.7.3.0 was already up, and the updater would never offer a second build with the same version.

## Licence

- MicTune is no longer GPL. `LICENSE` and `publish/COPYING.txt` now hold the MicTune License: free to download and use on any number of your own computers, including at paid events, in a venue, a school or a business; not open source; no selling, sharing, redistributing, changing or reverse engineering; the names and logos stay JC Fries Studio's.
- The wording follows the DropDeck License, so the two products read the same way.
- `NOTICE.txt` and `publish/NOTICE.txt`: section 1 no longer says the filter is built on another project or that MicTune is GPL. It now says what is true: the filter is MicTune's own code, written against Microsoft's audio processing object documentation, and the registry value names and effect GUIDs it uses are facts about Windows. Section 7 says what MicTune's own licence is. The other sections (SDK headers, NAudio, Zig, .NET, NVDA controller client) are unchanged.
- `publish/LICENSES.txt` now lists what actually ships: NAudio 2.2.1 (MIT), the .NET 10 runtime and Windows Forms (MIT), and nvdaControllerClient.dll 2026.3.2 (LGPL 2.1, full text included). NSIS, Zig and the Windows SDK headers are listed as build tools only. The old text about the compressor plugin being written against a VST layout, and the mention of Equalizer APO as something MicTune works with, are gone.

## Name

- No person's name appears in MicTune any more; the maker is JC Fries Studio everywhere. Changed in `LICENSE`, `COPYING.txt`, `NOTICE.txt`, `publish/LICENSES.txt`, the copyright string the filter DLL registers (`apo/MicTuneAPO.cpp`), the copyright value written to the filter's registry key (`src/OwnApo.cs`, which also still said "GPL v2 or later"), and the About text.

## About screen

- New About window (`src/AboutForm.cs`, text in `src/AboutInfo.cs`), opened by Alt+B or About MicTune in the tray menu. It shows the app name and version, "Made by JC Fries Studio", one line about the licence, the third-party credits (NAudio, NVDA controller client, .NET) and two buttons: "Contact developer", which opens https://github.com/JC-Fries-Studio/MicTune/issues, and "Send feedback or make a request", which opens a feedback window. The text sits in a read-only box so a screen reader can read it line by line.
- The feedback window (`src/FeedbackForm.cs`, the post in `src/Feedback.cs`): one message box and a Send button. The message box has the focus when the window opens, so a keyboard-only user can type straight away. Send posts the message with the app name and version in the background through a form-to-email service, so there is no account to make and no mail program or browser opens. Success says "Sent. Thank you." and the app speaks it; a failure says "It was not sent. Check your internet connection and try again." and keeps the typed message so one more press retries. No email address is shown anywhere in the app, and there is no placeholder for one.

## Filter DLL

- `apo/MicTuneAPO.cpp`: the COM plumbing (aggregation, the interface face table, `DllGetClassObject`, registration, `NegotiateFormat`, `LockForProcess`) was rewritten for MicTune, and the 1.7.2.2 stream reset (`Reset` restarts the voice and chain filters with fresh state) is in it. The DSP it calls (`plugin/mm_chain.h`, `plugin/mm_voice.h`, `apo/mm_apo_glue.h`) is unchanged.
- The copyright string the DLL registers no longer says GPL and no longer names a person.
- Checked on Linux, not on Windows: the sound path was compared sample for sample against the previous build (42 buffers, 1/2/4/6/8 channels, 44.1/48/96 kHz, in place and separate buffers, every mode, safe mode, silent and NaN input): difference exactly zero. See `tests-linux/apo_shell/`.

## Removed

- `fallback/MicTuneAPO-1.6.2.dll` and `use-1.6.2-filter.bat` are gone. Going back is Alt+Y (removes the filter and puts the microphone's saved settings back) or `recovery\recovery.bat`.

## Documentation

- `publish/README.txt`: "Needed first" and the setup steps now describe MicTune's own mic filter instead of Equalizer APO; the 1.6.2 fallback paragraph is gone; the portable-version paragraph lists the files that are really in the zip; the licence and credits lines are corrected; the About line describes the new window.
- `README.md`: the same correction in the one line that said MicTune uses Equalizer APO, and the licence line.

## Not tested

The same as before: nothing here has been built or run on Windows. The installer, the filter DLL, the licence screens and the Setup were built on Linux.
