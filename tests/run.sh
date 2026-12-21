#!/bin/bash
# Builds and runs the tests of src/core (Linux or Mac). SAN=1: with the address and undefined behaviour checks. run.sh [rounds of damaged data]
set -e -o pipefail
cd "$(dirname "$0")/.."
S=source/GMMeshOpt_gml/extensions/GMMeshOpt/source
O=$(mktemp -d); trap 'rm -rf "$O"' EXIT
F="-O2 -g -ffp-contract=off"; [ -n "$SAN" ] && F="-O1 -g -ffp-contract=off -fsanitize=address,undefined -fno-sanitize-recover=undefined"
INC="-I$S/src/core -I$S/third_party -I$S/third_party/meshoptimizer"
export F INC O S
printf '%s\n' $S/third_party/meshoptimizer/*.cpp | xargs -P 4 -I{} sh -c 'clang++ -std=c++17 $F -w -include $S/third_party/gmmeshopt_names.h $INC -c $1 -o $O/$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp tests/core_test.cpp | xargs -P 4 -I{} sh -c 'clang++ -std=c++17 $F -Wall -Wextra -Wshadow $INC -c $1 -o $O/our_$(basename $1).o' _ {}
clang++ $F $O/*.o -o $O/core_test
"$O/core_test" ${1:-3000}
