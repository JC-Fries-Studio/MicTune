# SoundSetup 1.7.3.15

## The program folder moves to C:\Program Files\SoundSetup

A fresh install goes to `C:\Program Files\SoundSetup`.

An update from the old `C:\Program Files\MicTune` folder moves the install:

1. `.onInit` reads `InstallLocation` from `HKLM\Software\Microsoft\Windows\CurrentVersion\Uninstall\JCFriesStudio.MicTune`,
   takes the folder name, and when it is `MicTune` sets `$INSTDIR` to `$PROGRAMFILES64\SoundSetup` and remembers the old
   folder in `$MigrateFrom`. A folder the user chose with another name is kept as it is.
2. Everything is installed into the new folder, and the same uninstall key is written with the new `InstallLocation`,
   `DisplayIcon`, `UninstallString` and `QuietUninstallString`, so Windows still sees one app, upgraded.
3. `MigrateOldFolder` deletes the old program and its uninstaller at once, so nothing in the old folder can be started;
   deletes the rest of the old files; deletes `MicTuneAPO.dll`, `MicTuneVstHost.exe`, `MicTuneTestVst.dll` and any
   staged `.new` copies with `/REBOOTOK`, because the Windows audio service may have them loaded; then removes the folder,
   and if anything is left, registers `RMDir /REBOOTOK` on it, sets the reboot flag and sets `$R5`, so the finish page
   says a restart finishes it.
4. The stale start-with-Windows values (`SoundSetup` and `MicTune`, with their `StartupApproved` entries) are removed;
   SoundSetup writes its own again from the new folder at its next start.

## The filter's registration follows the move

`HKCR\CLSID\{A3F1C2E4-7B5D-4A96-8E2C-1D0F9B8A7C65}\InprocServer32` names the full path of `MicTuneAPO.dll`. An
install made from the old folder points at the old copy, which the migration deletes, so the microphone would lose its
filter at the next start. New command `--ownapo-repoint` (`OwnApo.ElevatedRepoint`) rewrites that value to the copy in
the running folder. It does nothing when the filter was never installed, and writes nothing when the value already
names this copy. Setup runs it during a migration, before `MigrateOldFolder`.

## What stays where it is

`C:\ProgramData\MicTune` (the VST plugin folder) does not move. `MicTuneAPO.dll` and `MicTuneVstHost.exe` are prebuilt
binaries that hardcode that path, and they cannot be rebuilt on this machine (no Zig or Windows SDK headers), so moving
it would break VST hosting. Registry key `SOFTWARE\JCFriesStudio\MicTune`, the uninstall key, the filter and host file
names, the task names and the app's own settings folder (`%APPDATA%\SoundSetup`) are unchanged.

## Tests

New 1.7.3.15 tests in `tests/Program.cs` cover the default folder, the old-folder detection and the custom-folder
exception, the unchanged uninstall key, the no-op path when there is no old folder, the immediate deletion of the old
program and uninstaller, the `/REBOOTOK` deletions and folder removal with the reboot flag, the removal of the stale Run
values, the repoint call ordering, the finish page wording, the logon task and shortcuts pointing at `$INSTDIR`, and the
app-side repoint command.

471 + new tests pass, 0 fail.
