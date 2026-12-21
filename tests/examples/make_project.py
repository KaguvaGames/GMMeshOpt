"""Makes a project that tries the scripts in examples/ with GMglTF and GMRender3D, in a folder of its own. Nothing else is changed.

    python tests/examples/make_project.py <new folder> [folder that has the GMglTF and GMRender3D repositories]
"""
import os, re, shutil, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

out = os.path.abspath(sys.argv[1])
repos = os.path.abspath(sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, '..'))
if os.path.exists(out):
    sys.exit('give a folder that does not exist yet')
shutil.copytree(os.path.join(ROOT, 'source', 'GMMeshOpt_gml'), out, ignore=shutil.ignore_patterns('out', 'objects', 'rooms', 'scr_mo_tests', 'scr_mo_pages'))
res = {}


def take(folder, name, unwanted):
    text = open(os.path.join(folder, name + '.yyp'), encoding='utf-8').read()
    for path in re.findall(r'"path":"([^"]+\.yy)"', text):
        kind, thing = path.split('/')[:2]
        if kind in ('extensions', 'scripts', 'shaders', 'fonts') and not re.search(unwanted, path):
            res[thing] = path
            to = os.path.join(out, kind, thing)
            if not os.path.exists(to):
                shutil.copytree(os.path.join(folder, kind, thing), to, ignore=shutil.ignore_patterns('out', 'third_party', 'src', 'code_gen'))
                yy = os.path.join(to, thing + '.yy')  # all in one folder of the asset browser
                text2 = open(yy, encoding='utf-8').read()
                text2 = re.sub(r'"path":\s*"folders/[^"]*"', '"path":"folders/Demo.yy"', text2)
                write(yy, text2)


take(out, 'GMMeshOpt', 'scr_mo_tests|scr_mo_pages')
take(os.path.join(repos, 'GMglTF', 'source', 'GMglTF_gml'), 'GMglTF', 'scr_gl_')
take(os.path.join(repos, 'GMRender3D', 'source', 'GMRender3D_gml'), 'GMRender3D', 'scr_r3_')
files = [('meshopt_demo', 'helmet.gmo')]
os.makedirs(os.path.join(out, 'datafiles', 'models'))
for f in ('avocado.glb', 'fox.glb'):
    shutil.copy(os.path.join(repos, 'GMglTF', 'source', 'GMglTF_gml', 'datafiles', 'models', f), os.path.join(out, 'datafiles', 'models', f))
    files.append(('models', f))
for s in ('meshopt_gltf', 'meshopt_render3d'):
    write(os.path.join(out, 'scripts', s, s + '.yy'), script_yy(s))
    shutil.copy(os.path.join(ROOT, 'examples', s + '.gml'), os.path.join(out, 'scripts', s, s + '.gml'))
    res[s] = f'scripts/{s}/{s}.yy'
o = os.path.join(out, 'objects', 'obj_examples')
write(os.path.join(o, 'obj_examples.yy'), object_yy('obj_examples', [(0, 0), (0, 8), (64, 8)], None))
for f in ('Create_0', 'Draw_0', 'Draw_64'):
    shutil.copy(os.path.join(ROOT, 'tests', 'examples', f + '.gml'), os.path.join(o, f + '.gml'))
write(os.path.join(out, 'rooms', 'rm_examples', 'rm_examples.yy'), room_yy('rm_examples', ['obj_examples']))
res['obj_examples'] = 'objects/obj_examples/obj_examples.yy'
res['rm_examples'] = 'rooms/rm_examples/rm_examples.yy'
write(os.path.join(out, 'GMMeshOpt.yyp'), project_yy('GMMeshOpt', list(res.items()), ['rm_examples'], files))
p = os.path.join(out, 'scripts', 'scr_mo_demo', 'scr_mo_demo.gml')
write(p, open(p, encoding='utf-8').read().replace('obj_mo_app.autotest', 'true'))
print(len(res), 'resources in', out)
