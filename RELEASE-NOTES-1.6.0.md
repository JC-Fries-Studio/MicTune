# MicTune 1.6.0 (EXPERIMENTAL, not tested on real Windows by the builder)

## What changed
1. No .NET install any more. MicTune.exe is now a self-contained build: the .NET 10 runtime and Windows Forms are inside it. Setup no longer checks for the runtime or opens a download page. Setup and each update are about 50 MB (1.5.9 was about 0.6 MB). It is not trimmed and not compiled ahead of time, because trimming can break NAudio's COM calls and Windows Forms screen-reader support. The window app is still the same accessible Windows Forms app, not a rewrite.
2. Start with Windows, audited and fixed (see below).
3. NOTICE.txt and LICENSES.txt now credit the bundled Microsoft .NET runtime and Windows Forms (MIT). No VST code or claims: nothing about VST ships in 1.6.0.
4. The microphone filter (MicTuneAPO.dll) is exactly the 1.5.8 file that is already proven to run in the audio service. It was not rebuilt. 1.5.9's profile fix and Install on all microphones (Alt+S) are included.

## Start with Windows: what was checked by reading the code
- The entry is HKCU\Software\Microsoft\Windows\CurrentVersion\Run, value "MicTune", data: "<path to MicTune.exe>" --tray. The same entry is used by the checkbox (Alt+W) and by Setup's "Start MicTune with Windows" page.
- The path is Environment.ProcessPath, which for the self-contained single file is MicTune.exe itself, so the entry still points at the right file after this change. If the path is stale (an old copy), MicTune repairs it on its next start.
- --tray starts hidden in the notification area. A second start only brings the existing window up (mutex).
- Silent updates keep the choice (on stays on, off stays off). Uninstall deletes the Run value for the user who ran it.
- Bug found and fixed: Windows 10/11 has its own switch (Task Manager, Startup apps; stored in HKCU\...\Explorer\StartupApproved\Run). If MicTune was switched off there, the Run entry stayed, so MicTune's checkbox looked ticked but Windows never started it. Now the checkbox shows unticked in that case, ticking it (or Setup's choice) turns Windows' switch back on.
- Not fixed, only noted: uninstall removes the Run value only for the account that runs the uninstaller. Other Windows accounts that enabled it keep a dead entry (harmless; it points at a missing file).

## NOT tested on Windows
Everything. Not run on Windows: the self-contained exe starting, its size and antivirus behaviour (it is an unsigned 52 MB file; SmartScreen warnings may be stronger), Setup without the .NET check, the Windows startup switch handling (the format of the StartupApproved value is from Microsoft's undocumented behaviour: first byte even = on, odd = off), logging in with the tray start, and the update path from 1.5.9 (the update download is now about 50 MB). The 1.5.8 and 1.5.9 untested items still apply, including the multi-microphone install and rollback.
