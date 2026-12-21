#!/bin/bash
# From the laptop: makes datafiles/meshopt_demo/helmet.gmo from SciFiHelmet.bin.  make_model.sh <SciFiHelmet.bin>
set -e
IN="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; cd "$(dirname "$0")/../.."
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
python -I tools/make_model.py "$IN" "$T/raw"
S=source/GMMeshOpt_gml/extensions/GMMeshOpt/source
tar cf - tools/pack_model.cpp $S/src/core $S/third_party -C "$T" raw | ssh macmini 'rm -rf /tmp/gmmo_model; mkdir /tmp/gmmo_model; cd /tmp/gmmo_model; tar xf -; cd source/GMMeshOpt_gml/extensions/GMMeshOpt/source
clang++ -std=c++17 -O2 -w -ffp-contract=off -include third_party/gmmeshopt_names.h -Isrc/core -Ithird_party -Ithird_party/meshoptimizer ../../../../../tools/pack_model.cpp src/core/*.cpp third_party/meshoptimizer/*.cpp -o /tmp/gmmo_model/pack && /tmp/gmmo_model/pack /tmp/gmmo_model/raw /tmp/gmmo_model/out >&2; cat /tmp/gmmo_model/out; rm -rf /tmp/gmmo_model' > source/GMMeshOpt_gml/datafiles/meshopt_demo/helmet.gmo
ls -l source/GMMeshOpt_gml/datafiles/meshopt_demo
