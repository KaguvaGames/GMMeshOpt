# Notes for developers

## Where things are

E = `source/GMMeshOpt_gml/extensions/GMMeshOpt`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMMeshOpt_API` and most of `E/*.yy` from it |
| `S/src/core/mesh.*` | meshes, levels, order, strips, rounding, packing, statistics. No GameMaker in it |
| `S/src/core/codec.cpp` | the file format, and meshoptimizer's own formats |
| `S/src/native/GMMeshOpt_native.cpp` | the functions of the spec: checks of arguments, buffers, handles, the thread, callbacks |
| `S/third_party` | meshoptimizer as it comes from its author ([VERSION.txt](../source/GMMeshOpt_gml/extensions/GMMeshOpt/source/third_party/VERSION.txt)), and `gmmeshopt_names.h` |
| `tools/web` | the same C++ as WebAssembly: `build_wasm.sh` (needs emsdk), `bridge.js`, `make_web.py` -> `E/GMMeshOpt.js` |
| `scripts/GMMeshOpt_Tools` | the functions that make buffers and have optional arguments, `MeshoptModel` |
| `scripts/scr_mo_*`, `objects/obj_mo_app`, `shaders/sh_mo_*` | demo, measurements and self-test. `tools/gen_demo_yy.py` makes their .yy files |
| `examples` | scripts for GMglTF and GMRender3D. `tests/examples/make_project.py` makes a project that tries them |
| `tools/make_model.py`, `tools/pack_model.cpp` | make the demo's helmet (`tools/mac/make_model.sh`) |

## How it works

- **Levels** share the vertices of the full mesh. Each is made from the full mesh: from the one before it would be faster, but errors would add up to about twice as much. The chain stops when a level saves less than a tenth.
- **Results of the extension** (triangles, files) are made first and held; GML asks for the size, makes a buffer of it, and `__meshopt_held_read` fills it.
- **The same bytes everywhere:** everything is compiled with `-ffp-contract=off`. Without it, ARM processors join a multiplication and an addition into one step and round differently.
- **Names.** GMRender3D's Filament has a meshoptimizer of its own. On iOS all extensions land in one program, so every outer name gets the prefix `gmmo_` from `gmmeshopt_names.h`, which is included before everything else. `tools/make_names.py` writes that file.
- **In the background:** one thread, one mesh after the other, on a copy that only that thread sees. A destroyed mesh stops its work.
- **The file:** "GMMO", version, sizes, attributes, packing numbers, then vertices and the levels' triangles in meshoptimizer's formats, and a CRC-32 at the end. Everything is checked before memory is taken.

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh` (also puts the HTML5 fixes back) |
| Windows | `tools/windows/mo_build.ps1`; with Igor and the self-test: `mo_task.ps1` |
| Linux | `tools/linux/mo_build.sh` (Ubuntu 22.04 for its older glibc) |
| macOS, with the self-test | `tools/mac/mo_run_mac.sh` |
| Android | `tools/windows/mo_android.ps1`, then `mo_apk.ps1` (`-Android` and `-Runtime` say where the tools are) |
| iOS | `tools/mac/mo_ios_build.sh`, then `mo_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `run_web.sh` |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder.

## Test

- `bash tests/run.sh` and `SAN=1 bash tests/run.sh` (address and undefined behaviour sanitizers): the C++ alone.
- The demo tests itself with `GMMESHOPT_AUTOTEST=1`, `-autotest` or `?autotest=1`, writes `gmmeshopt_autotest_log.txt` (last line `RESULT=PASS` or `FAIL`) and a picture of each page.
- `GMMESHOPT_SPEED=1`, `-speed` or `?speed=1`: only the measurements, with 60 rounds. Let nothing else run.
- The checksums are in `mo_known()`, the number of checks in `MO_CHECKS`. A run that leaves something out is no pass.

## A newer meshoptimizer

Replace the files in `S/third_party/meshoptimizer`, note version and sha256 in `VERSION.txt`, run `make_names.py`, then all tests. A newer simplifier makes other levels: take the new checksums from the log of one platform, and all others must agree. Its file formats are stable, so old files still load.

## Traps that cost time

- A vertex buffer needs its vertex format as long as it is drawn: `vertex_submit` fails after `vertex_format_delete`. So `meshopt_mesh_get_format` keeps one for each kind of vertex.
- Strips are larger than lists when triangles share no vertices (flat shading): up to 5 vertices for each triangle. `MeshoptModel` compares both.
- A header named `limits.h` hides the system's on macOS.
- extgen's C++ writes into buffers without telling GameMaker how much: `buffer_set_used_size` afterwards.
- GML reads `[#c9d3e4` as access to a grid. Write `[ #c9d3e4`.
