# SoundSetup 1.7.3.21

## The mute hotkey mutes the microphone chosen in the app

Before this build `MicMute.Toggle` always took the Windows default capture endpoint for `Role.Console` and
`Role.Communications` and flipped `IAudioEndpointVolume.Mute` on them. On his machine Windows' default recording device
is a different microphone from the one SoundSetup uses, so the hotkey muted the wrong one.

- `MicMute.ToggleSelected(string? appEndpointId)` resolves the endpoint the app has selected with
  `MMDeviceEnumerator.GetDevice(id)` and flips its `IAudioEndpointVolume.Mute`. Same Core Audio call, aimed at the
  chosen endpoint instead of the role default. Nothing else in Windows is touched.
- The decision is a pure function so it can be tested: `MicMute.Choose(hasAppDeviceId, appDeviceExists)`.
  - A chosen microphone that is connected: `Target.AppDevice`, muted or unmuted.
  - No chosen microphone at all (an install that has never picked one): `Target.WindowsDefault`, the old behaviour,
    because the app has no microphone of its own to mute yet.
  - A chosen microphone that is unplugged or gone: `Target.MissingAppDevice`. Nothing is muted, the Windows default is
    left alone, and the window says "The microphone chosen in SoundSetup is not connected, so nothing was muted",
    with the device name when it is known (`MicMute.MissingCue`).
- `MainForm.ToggleMute` passes `SelectedMic?.Id ?? settings.DeviceId` and keeps the rest as it was: the same hotkey,
  the same "Mic muted" / "Mic on" cue through the screen reader, else the Windows voice, else the beep, the same tray
  tick and the same status line.
- The button's description now says it switches the microphone chosen in the window, and that the Windows default is
  left alone.

## The filter method

Nothing changes there: the mute is on the capture endpoint, not in the filter. With the own mic filter the endpoint is
the same device the filter runs on, so muting it stops the sound for every app exactly as before, and the filter keeps
running (it just receives silence).

## Tests

New 1.7.3.21 tests cover the three cases of `MicMute.Choose`, the missing-microphone cue with and without a name, that
`ToggleMute` passes the app's selected device, and that the old role-default call is only the no-choice path.
