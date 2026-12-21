#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMMeshOpt.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMMeshOpt/source/GMMeshOpt_gml/extensions/GMMeshOpt/source; O=/tmp/gmmeshopt_wasm; rm -rf $O; mkdir -p $O; cd $O
T=$S/third_party
INC="-I$T -I$T/meshoptimizer -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
F="-O2 -DNDEBUG -fno-exceptions -fno-rtti -fvisibility=hidden -ffunction-sections -fdata-sections -ffp-contract=off -ffile-prefix-map=$HOME/=/"
export INC F T
printf '%s\n' $T/meshoptimizer/*.cpp | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -w -include $T/gmmeshopt_names.h $INC -c $1 -o lib_$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -Wall -Wextra $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMMeshOptInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMMeshOpt.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sMAXIMUM_MEMORY=2GB -sINITIAL_MEMORY=4MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMMeshOpt.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmmeshopt_wasm/GMMeshOpt.wasm _work/web/
ssh macmini 'rm -rf /tmp/gmmeshopt_wasm'
python tools/web/make_web.py _work/web/GMMeshOpt.wasm
python tools/web/make_web.py --yy
