// Makes a file for meshopt_mesh_load from raw triangles: pack_model <in> <out>. in: 8 floats for each vertex (position, normal,
// texture coordinate), 3 vertices for each triangle. tools/make_model.py writes it
#include "mesh.h"

#include <cstdio>

using namespace gmmeshopt;

int main(int argc, char** argv)
{
    if (argc < 3)
        return 2;
    std::vector<unsigned char> raw, packed;
    std::FILE* f = std::fopen(argv[1], "rb");
    if (!f)
        return 2;
    unsigned char part[65536];
    for (std::size_t n; (n = std::fread(part, 1, sizeof part, f)) > 0;)
        raw.insert(raw.end(), part, part + n);
    std::fclose(f);
    Layout l;
    l.stride = 32;
    l.attributes = {{Position, Float3, 0}, {Normal, Float3, 12}, {Texcoord, Float2, 24}};
    Input in;
    in.vertices = raw.data();
    in.count = raw.size() / 32;
    Mesh m;
    Fail e;
    if (!create(in, l, m, e) || !encode(m, packed, e))
    {
        std::printf("%s\n", e.message.c_str());
        return 1;
    }
    f = std::fopen(argv[2], "wb");
    if (!f || std::fwrite(packed.data(), 1, packed.size(), f) != packed.size() || std::fclose(f) != 0)
        return 1;
    std::printf("%zu vertices in, %zu different, %zu triangles, %zu bytes\n", in.count, m.count, m.levels[0].indices.size() / 3, packed.size());
    return 0;
}
