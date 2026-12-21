#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMMeshOpt.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMMeshOpt/source/GMMeshOpt_gml/extensions/GMMeshOpt
ssh macmini "cd ~/Github && tar cf - GMMeshOpt/docs GMMeshOpt/source/GMMeshOpt_gml/scripts/GMMeshOpt_API GMMeshOpt/source/GMMeshOpt_gml/scripts/ExtensionCore_api \
  $E/GMMeshOpt.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json \
  \$(ls -d $E/libGMMeshOpt.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
