"""Turns the Khronos sample model SciFiHelmet (CC0 1.0) into raw triangles for tools/pack_model.cpp, in GameMaker's axes (z up).

    python -I tools/make_model.py SciFiHelmet.bin helmet.raw

The numbers below are the offsets that SciFiHelmet.gltf gives. Get both files from github.com/KhronosGroup/glTF-Sample-Assets
"""
import struct, sys

data = open(sys.argv[1], "rb").read()
index = struct.unpack_from("<70074I", data, 0)
pos = struct.unpack_from("<210222f", data, 280296)
nor = struct.unpack_from("<210222f", data, 1121184)
tex = struct.unpack_from("<140148f", data, 3083256)
out = bytearray()
for t in range(0, len(index), 3):
    # y and z are swapped, which mirrors the model; GameMaker's 3D view mirrors it back;
    # two corners change places too, so that front faces are clockwise
    for i in (index[t], index[t + 2], index[t + 1]):
        out += struct.pack("<8f", pos[i * 3], pos[i * 3 + 2], pos[i * 3 + 1], nor[i * 3], nor[i * 3 + 2], nor[i * 3 + 1], tex[i * 2], tex[i * 2 + 1])
open(sys.argv[2], "wb").write(out)
print(len(index), "vertices", min(pos), max(pos))
