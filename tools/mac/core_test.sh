#!/bin/bash
# From the laptop: sends the C++ sources to the Mac and tests it there
cd "$(dirname "$0")/../.."; S="source/GMMeshOpt_gml/extensions/GMMeshOpt/source/src source/GMMeshOpt_gml/extensions/GMMeshOpt/source/third_party"
tar cf - tests $S | ssh macmini 'mkdir -p ~/Github/GMMeshOpt && cd ~/Github/GMMeshOpt && rm -rf '$S' && tar xf -' && ssh macmini "SAN=$SAN bash ~/tools/heavy.sh bash ~/Github/GMMeshOpt/tests/run.sh $*"
