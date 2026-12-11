#!/bin/sh
# Builds the MicTune release on Linux: tests, MicTune.exe, MicTuneAPO.dll, the installer and the two zips (exe only; no source zip).
# Needs: .NET 10 SDK, Zig with the Windows SDK headers (apo/build-apo.sh), gcc, nsis (makensis), zip.
set -e
cd "$(dirname "$0")"
V=1.7.3.1
export PATH="$HOME/.dotnet:$PATH"
OUT="$(pwd)/out"
rm -rf "$OUT" dist && mkdir -p "$OUT" dist/MicTune

# 1.7.3.0: plugin/MicTuneDynamics.dll is no longer built or shipped (the app does the voice clean-up itself).
gcc -O2 -Wall -o plugin/dyn_reference plugin/dyn_reference.c -lm

# MicTuneAPO.dll (experimental own mic filter, 1.4.0). Rebuilt with Zig when the Windows SDK headers are there (see apo/build-apo.sh); otherwise the apo/MicTuneAPO.dll that is already in the tree is used.
if python3 -m ziglang version >/dev/null 2>&1 && [ -f "${MICTUNE_SDK_INC:-$HOME/w/sdk/inc}/audioenginebaseapo.h" ]; then apo/build-apo.sh; elif [ ! -f apo/MicTuneAPO.dll ]; then echo "No Zig/SDK headers and no apo/MicTuneAPO.dll"; exit 1; else echo "Zig or SDK headers missing: reusing apo/MicTuneAPO.dll"; fi

(cd tests && dotnet run -c Release) > "$OUT/../test-results.txt" || { tail -20 "$OUT/../test-results.txt"; echo "TESTS FAILED"; exit 1; }
tail -2 "$OUT/../test-results.txt"

# The C voice clean-up (plugin/mm_voice.h) must give the same samples as the C# one.
mkdir -p "$OUT/vd" && (cd tests && MICTUNE_DUMP="$OUT/vd" dotnet run -c Release > /dev/null)
gcc -O2 -Wall -o tests-linux/voice_test tests-linux/voice_test.c -lm && tests-linux/voice_test "$OUT/vd" | tail -4 || { echo "C VOICE TEST FAILED"; exit 1; }

# The APO sample loop (apo/mm_apo_glue.h) is the same code MicTuneAPO.dll runs: test it on the host.
gcc -O2 -o tests-linux/apo_glue_test tests-linux/apo_glue_test.c -lm && tests-linux/apo_glue_test | tail -12 || { echo "APO GLUE TEST FAILED"; exit 1; }

# 1.7.0: the VST2 host core and the link, tested on the host with MicTune's test plugin loaded like a real plugin file.
gcc -O2 -fPIC -shared -o tests-linux/MicTuneTestVst.so apo/MicTuneTestVst.c && gcc -O2 -o tests-linux/vst2_test tests-linux/vst2_test.c -lm -ldl && (cd tests-linux && ./vst2_test ./MicTuneTestVst.so | tail -3) || { echo "VST2 HOST TEST FAILED"; exit 1; }
gcc -O2 -o tests-linux/vst_link_test tests-linux/vst_link_test.c -lm && tests-linux/vst_link_test | tail -2 || { echo "VST LINK TEST FAILED"; exit 1; }

dotnet publish src/MicTune.csproj -c Release -o dist/publish -warnaserror | tail -2
cp dist/publish/MicTune.exe publish/nvdaControllerClient.dll publish/NVDA-CONTROLLER-CLIENT-LICENSE.txt apo/MicTuneAPO.dll apo/MicTuneVstHost.exe apo/MicTuneTestVst.dll publish/README.txt publish/LICENSES.txt publish/NOTICE.txt publish/COPYING.txt publish/diagnose.bat publish/diagnose.ps1 dist/MicTune/

(cd installer && makensis -V2 -DSRCDIR=../dist/MicTune -DOUTFILE="$OUT/MicTune-$V-Setup.exe" MicTune.nsi)

# The checksum file the auto-update checks the Setup against. Upload it to the GitHub release with the Setup, names unchanged.
(cd "$OUT" && sha256sum "MicTune-$V-Setup.exe" > "MicTune-$V-Setup.exe.sha256")

mkdir -p dist/setup
cp "$OUT/MicTune-$V-Setup.exe" publish/README.txt publish/LICENSES.txt publish/NOTICE.txt publish/COPYING.txt dist/setup/
(cd dist/setup && zip -q -9 "$OUT/MicTune-$V-Setup.zip" MicTune-$V-Setup.exe README.txt LICENSES.txt NOTICE.txt COPYING.txt)
(cd dist/MicTune && zip -q -9 "$OUT/MicTune-$V-portable.zip" MicTune.exe nvdaControllerClient.dll NVDA-CONTROLLER-CLIENT-LICENSE.txt MicTuneAPO.dll MicTuneVstHost.exe MicTuneTestVst.dll diagnose.bat diagnose.ps1 README.txt LICENSES.txt NOTICE.txt COPYING.txt)
ls -la "$OUT"
