"""Writes third_party/gmmeshopt_names.h. Run it after an update of meshoptimizer: python tools/make_names.py"""
import pathlib
import re

T = pathlib.Path(__file__).resolve().parents[1] / 'source/GMMeshOpt_gml/extensions/GMMeshOpt/source/third_party'
text = (T / 'meshoptimizer/meshoptimizer.h').read_text(encoding='utf-8')
names = set(re.findall(r'\b(meshopt_[a-z]\w*)\s*\(', text)) | {'meshopt_Allocator', 'meshopt_IndexAdapter'}
out = """// Made by tools/make_names.py: every outer name of meshoptimizer gets a prefix, so that another extension with its own copy of the
// library (GMRender3D has one) cannot clash with ours in one program (iOS). Included before every file that uses the library.
#pragma once
#define meshopt gmmo_meshopt // its C++ namespace
"""
out += ''.join(f'#define {n} gmmo_{n}\n' for n in sorted(names))
(T / 'gmmeshopt_names.h').write_text(out, encoding='utf-8', newline='\n')
print(len(names), 'names')
