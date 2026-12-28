"""Writes the demo's .yy files and GMMeshOpt.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMMeshOpt_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_mo_app')
write(os.path.join(d, 'obj_mo_app.yy'), object_yy('obj_mo_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_mo_army", "scr_mo_demo", "scr_mo_pages", "scr_mo_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
SHADERS = ["sh_mo_army", "sh_mo_lit", "sh_mo_packed", "sh_mo_plain"]
for s in SHADERS:
    write(os.path.join(G, 'shaders', s, s + '.yy'), shader_yy(s))
write(os.path.join(G, 'rooms', 'rm_mo_demo', 'rm_mo_demo.yy'), room_yy('rm_mo_demo', ['obj_mo_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMMeshOpt", "extensions/GMMeshOpt/GMMeshOpt.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMMeshOpt_API", "GMMeshOpt_Tools"] + SCRIPTS]
res += [("obj_mo_app", "objects/obj_mo_app/obj_mo_app.yy"), ("rm_mo_demo", "rooms/rm_mo_demo/rm_mo_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_mo", "fnt_mo_mono"]]  # tools/make_fonts.py
res += [(s, f"shaders/{s}/{s}.yy") for s in SHADERS]
files = [(f, n) for f in ["meshopt_demo"] for n in sorted(os.listdir(os.path.join(G, 'datafiles', f)))]
write(os.path.join(G, 'GMMeshOpt.yyp'), project_yy('GMMeshOpt', res, ['rm_mo_demo'], files))
print('ok', len(res), 'resources')
