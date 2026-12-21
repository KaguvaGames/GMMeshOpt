// Tests of src/core without GameMaker: every function, wrong input, and thousands of damaged files. core_test [rounds]
#include "mesh.h"

#include <cfloat>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <map>

using namespace gmmeshopt;

static int passed = 0, failed = 0;
static void check(bool ok, const std::string& what)
{
    ok ? passed++ : failed++;
    if (!ok)
        std::printf("FAIL %s\n", what.c_str());
}
static unsigned int seed = 1;
static unsigned int rnd()
{
    seed = seed * 1664525u + 1013904223u;
    return seed >> 8;
}

struct V
{
    float p[3], n[3];
    unsigned char c[4];
    float t[2];
};
static Layout layout()
{
    Layout l;
    l.stride = sizeof(V);
    l.attributes = {{Position, Float3, 0}, {Normal, Float3, 12}, {Colour, Bytes4, 24}, {Texcoord, Float2, 28}};
    return l;
}
static V at(int i, int j, int n) // a wavy ring; the seam of the texture coordinates makes double vertices
{
    const double a = (i % n) * 6.283185307179586 / n, b = (j % n) * 6.283185307179586 / n;
    const double r = 0.4 + 0.05 * std::sin(a * 7) * std::cos(b * 5);
    V v;
    const double x = std::cos(a) * (1 + r * std::cos(b)), y = std::sin(a) * (1 + r * std::cos(b)), z = r * std::sin(b);
    const double m[3] = {std::cos(a) * std::cos(b), std::sin(a) * std::cos(b), std::sin(b)};
    const double q[3] = {x, y, z};
    for (int k = 0; k < 3; k++)
    {
        v.p[k] = static_cast<float>(q[k]);
        v.n[k] = static_cast<float>(m[k]);
    }
    v.c[0] = static_cast<unsigned char>(128 + 100 * std::sin(a));
    v.c[1] = 90, v.c[2] = 200, v.c[3] = 255;
    v.t[0] = static_cast<float>(i) / n;
    v.t[1] = static_cast<float>(j) / n;
    return v;
}
static std::vector<V> ring(int n)
{
    std::vector<V> out;
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
        {
            const V a = at(i, j, n), b = at(i + 1, j, n), c = at(i + 1, j + 1, n), d = at(i, j + 1, n);
            for (const V& v : {a, b, c, a, c, d})
                out.push_back(v);
        }
    return out;
}
static Input input(const std::vector<V>& v)
{
    Input in;
    in.vertices = reinterpret_cast<const unsigned char*>(v.data());
    in.count = v.size();
    return in;
}
// Triangles as sorted text, so that order and starting corner don't matter but the direction does
static std::map<std::string, int> soup(const Mesh& m, const std::vector<unsigned int>& list, bool isStrip)
{
    std::map<std::string, int> out;
    const std::size_t s = static_cast<std::size_t>(m.layout.stride);
    const auto add = [&](unsigned int a, unsigned int b, unsigned int c) {
        if (a == b || b == c || a == c)
            return;
        std::string t[3];
        const unsigned int k[3] = {a, b, c};
        for (int i = 0; i < 3; i++)
            t[i].assign(reinterpret_cast<const char*>(&m.bytes[k[i] * s]), s);
        int first = 0;
        for (int i = 1; i < 3; i++)
            if (t[i] < t[first])
                first = i;
        out[t[first] + t[(first + 1) % 3] + t[(first + 2) % 3]]++;
    };
    if (isStrip)
        for (std::size_t i = 2; i < list.size(); i++)
            i % 2 == 0 ? add(list[i - 2], list[i - 1], list[i]) : add(list[i - 1], list[i - 2], list[i]);
    else
        for (std::size_t i = 0; i + 2 < list.size(); i += 3)
            add(list[i], list[i + 1], list[i + 2]);
    return out;
}

int main(int argc, char** argv)
{
    const int rounds = argc > 1 ? std::atoi(argv[1]) : 3000;
    Fail f;
    const int n = 48;
    const std::vector<V> v = ring(n);
    Mesh m;
    check(create(input(v), layout(), m, f), "create " + f.message);
    check(m.count == static_cast<std::size_t>((n + 1) * (n + 1)), "equal vertices are merged: " + std::to_string(m.count));
    check(m.levels[0].indices.size() == v.size() && m.dropped == 0, "all triangles are there");
    const auto first = soup(m, m.levels[0].indices, false);

    // order
    Mesh o = m;
    optimize(o, 7, 1.05f);
    check(soup(o, o.levels[0].indices, false) == first, "optimize keeps every triangle and its direction");
    const Stats a = analyze(m, m.levels[0]), b = analyze(o, o.levels[0]);
    check(b.transformsPerTriangle < a.transformsPerTriangle && b.transformsPerTriangle < 0.8, "better cache use: " + std::to_string(a.transformsPerTriangle) + " to " + std::to_string(b.transformsPerTriangle));
    check(b.overfetch <= a.overfetch + 0.01, "fetch");
    const std::vector<unsigned int> s = strip(o, o.levels[0]);
    check(soup(o, s, true) == first, "the strip has every triangle and its direction");
    check(s.size() < o.levels[0].indices.size() / 2, "the strip is shorter: " + std::to_string(s.size()));
    check(edges(o, o.levels[0]).size() == static_cast<std::size_t>(n * n * 3 * 2), "each edge once: " + std::to_string(edges(o, o.levels[0]).size()));

    // the strip as input
    std::vector<V> sv;
    for (const unsigned int i : s)
    {
        V q;
        std::memcpy(&q, &o.bytes[i * sizeof(V)], sizeof(V));
        sv.push_back(q);
    }
    Input in = input(sv);
    in.strip = true;
    Mesh back;
    check(create(in, layout(), back, f) && soup(back, back.levels[0].indices, false) == first, "a strip as input");

    // indices as input
    for (const int size : {2, 4})
    {
        std::vector<unsigned char> raw;
        for (const unsigned int i : m.levels[0].indices)
            for (int k = 0; k < size; k++)
                raw.push_back(static_cast<unsigned char>(i >> (8 * k)));
        Input q;
        q.vertices = m.bytes.data();
        q.count = m.count;
        q.indices = raw.data();
        q.indexCount = m.levels[0].indices.size();
        q.indexSize = size;
        check(create(q, layout(), back, f) && soup(back, back.levels[0].indices, false) == first, "indices as input");
        raw[0] = raw[1] = 255;
        check(!create(q, layout(), back, f) && f.code == InvalidData, "an index that is too large");
    }

    // simplify
    SimplifyOptions so;
    so.triangles = 1000;
    Level l;
    check(simplify(o, o.levels[0].indices, so, l, f) && l.indices.size() <= 3000 * 11 / 10 && l.indices.size() > 1500, "1000 triangles: " + std::to_string(l.indices.size() / 3));
    check(l.error > 0 && l.error < 0.2f, "its error: " + std::to_string(l.error));
    so.triangles = 0;
    so.error = 0.01;
    check(simplify(o, o.levels[0].indices, so, l, f) && l.error <= 0.0101f && l.indices.size() < o.levels[0].indices.size(), "an error of 0.01: " + std::to_string(l.indices.size() / 3) + " triangles");
    so.error = -1;
    for (const int flags : {0, 1, 2, 4, 8, 16, 17, 15, 31})
    {
        so.flags = flags;
        so.triangles = 300;
        check(simplify(o, o.levels[0].indices, so, l, f) && l.indices.size() % 3 == 0 && !l.indices.empty(), "flags " + std::to_string(flags) + ": " + std::to_string(l.indices.size() / 3));
    }
    so = SimplifyOptions();
    check(buildLevels(o, 5, 0.5, so, back.levels, f) && back.levels.size() == 5, "5 levels");
    for (std::size_t i = 0; i < back.levels.size(); i++)
    {
        const Level& k = back.levels[i];
        std::printf("level %d: %d triangles, error %.5f\n", static_cast<int>(i) + 1, static_cast<int>(k.indices.size() / 3), static_cast<double>(k.error));
        check(i == 0 || (k.error >= back.levels[i - 1].error && k.indices.size() < back.levels[i - 1].indices.size()), "each level is coarser");
    }
    for (Level& k : back.levels)
        o.levels.push_back(std::move(k));
    std::vector<std::map<std::string, int>> all;
    for (const Level& k : o.levels)
        all.push_back(soup(o, k.indices, false));
    optimize(o, 7, 1.05f);
    for (std::size_t i = 0; i < o.levels.size(); i++)
        check(soup(o, o.levels[i].indices, false) == all[i], "ordering the vertices keeps level " + std::to_string(i));

    // rounding
    Mesh q = o;
    check(quantize(q, 12, 8, 12, 12, f) && q.levels.size() == o.levels.size(), "quantize");
    check(std::fabs(q.high[0] - o.high[0]) < 2.9f / 4096, "rounded positions are near");
    check(!quantize(q, 1, 0, 0, 0, f) && f.code == InvalidArgument, "1 bit is refused");
    check(!quantize(q, 24, 0, 0, 0, f), "24 bits are refused");

    // packing
    Mesh p;
    check(pack(o, p, f) && p.layout.stride == 16, "pack: " + std::to_string(p.layout.stride) + " bytes");
    float worst = 0;
    for (std::size_t i = 0; i < p.count; i++)
    {
        const unsigned char* d = &p.bytes[i * 16];
        for (int k = 0; k < 3; k++)
            worst = std::max(worst, std::fabs((d[k * 2] + d[k * 2 + 1] * 256) / 65535.f * p.packing.scale + p.packing.low[k] - p.positions[i * 3 + k]));
    }
    check(worst < 2.9f / 65535, "packed positions are near: " + std::to_string(worst));
    check(!pack(p, back, f) && f.code == NotPossible, "packing twice");
    check(!simplify(p, p.levels[0].indices, so, l, f) && f.code == NotPossible, "simplifying a packed mesh");

    // files
    std::vector<unsigned char> file, small;
    for (const Mesh* k : {&o, &q, &p})
    {
        check(encode(*k, file, f), "encode");
        std::printf("%d vertices of %d bytes, %d levels: %d bytes, crc %08x\n", static_cast<int>(k->count), k->layout.stride, static_cast<int>(k->levels.size()), static_cast<int>(file.size()), crc32(file.data(), file.size()));
        check(decode(file.data(), file.size(), back, f), "decode " + f.message);
        check(back.bytes == k->bytes && back.positions == k->positions && back.levels.size() == k->levels.size(), "the same vertices");
        for (std::size_t i = 0; i < back.levels.size(); i++)
            check(soup(back, back.levels[i].indices, false) == soup(*k, k->levels[i].indices, false) && back.levels[i].error == k->levels[i].error, "the same triangles");
    }
    // damage: with a wrong checksum it is refused, with a right one it may at most give another mesh
    int refused = 0;
    for (int i = 0; i < rounds; i++)
    {
        if (i % 3 == 0)
            check(encode(i % 2 ? o : p, file, f), "encode");
        std::vector<unsigned char> bad = file;
        const int hits = 1 + static_cast<int>(rnd() % 6);
        for (int k = 0; k < hits; k++)
            bad[rnd() % (i % 2 ? bad.size() : 200)] = static_cast<unsigned char>(rnd());
        if (rnd() % 4 == 0)
            bad.resize(rnd() % bad.size());
        Mesh d;
        if (bad != file)
            check(!decode(bad.data(), bad.size(), d, f), "damage is noticed");
        if (bad.size() > 16)
        {
            std::memcpy(bad.data(), "GMMO\1\0\0", 8);
            const std::uint32_t size = static_cast<std::uint32_t>(bad.size()), c = crc32(bad.data() + 16, bad.size() - 16);
            std::memcpy(&bad[8], &size, 4);
            std::memcpy(&bad[12], &c, 4);
            if (!decode(bad.data(), bad.size(), d, f))
                refused++;
            else
            {
                analyze(d, d.levels[0]);
                optimize(d, 7, 1.05f);
                encode(d, small, f);
                simplify(d, d.levels[0].indices, so, l, f);
            }
        }
    }
    std::printf("%d of %d damaged files with a right checksum refused, the others gave another mesh\n", refused, rounds);

    // raw formats
    std::vector<unsigned char> raw, open;
    check(encodeRaw(Vertices, o.bytes.data(), o.count, sizeof(V), raw, f) && decodeRaw(Vertices, 0, raw.data(), raw.size(), o.count, sizeof(V), open, f) && open == o.bytes, "raw vertices");
    for (const int codec : {static_cast<int>(Triangles), static_cast<int>(Indices)})
    {
        const std::vector<unsigned int>& t = o.levels[0].indices;
        check(encodeRaw(codec, reinterpret_cast<const unsigned char*>(t.data()), t.size(), 4, raw, f) && decodeRaw(codec, 0, raw.data(), raw.size(), t.size(), 4, open, f), "raw indices");
        check(open.size() == t.size() * 4, "their size");
        for (int i = 0; i < rounds; i++)
        {
            std::vector<unsigned char> bad = raw;
            bad[rnd() % bad.size()] = static_cast<unsigned char>(rnd());
            bad.resize(bad.size() - rnd() % 9);
            decodeRaw(codec, 0, bad.data(), bad.size(), t.size(), i % 2 ? 2 : 4, open, f);
        }
    }
    check(!decodeRaw(Vertices, Octahedral, raw.data(), raw.size(), 9, 12, open, f), "a filter with a wrong size");
    check(!decodeRaw(Vertices, 0, raw.data(), 4, 100000000, 32, open, f), "a bomb");

    // wrong input
    const float bads[] = {std::numeric_limits<float>::quiet_NaN(), std::numeric_limits<float>::infinity(), -1e30f};
    for (const float x : bads)
    {
        std::vector<V> w = v;
        w[77].p[1] = x;
        check(!create(input(w), layout(), back, f) && f.code == InvalidData, "a bad position");
        w = v;
        w[77].n[1] = x;
        w[78].t[0] = x;
        check(create(input(w), layout(), back, f), "bad normals are let through");
        check(simplify(back, back.levels[0].indices, so, l, f), "and simplified");
        check(quantize(back, 10, 10, 10, 10, f), "and rounded");
        check(!pack(back, p, f), "but not packed");
    }
    std::vector<V> few(v.begin(), v.begin() + 4);
    check(!create(input(few), layout(), back, f), "4 corners");
    few.resize(3);
    few[1] = few[0];
    check(!create(input(few), layout(), back, f), "no triangle left");
    few.clear();
    check(!create(input(few), layout(), back, f), "nothing");
    few.assign(3, v[0]);
    few[1].p[0] += 1;
    few[2].p[1] += 1;
    check(create(input(few), layout(), back, f), "one triangle");
    so.triangles = 0;
    for (const int flags : {0, 2, 8, 16, 31})
    {
        so.flags = flags;
        simplify(back, back.levels[0].indices, so, l, f);
        optimize(back, 7, 1.05f);
        analyze(back, l);
        check(encode(back, file, f) && decode(file.data(), file.size(), back, f), "a tiny mesh in a file");
    }
    for (int i = 0; i < rounds / 10; i++) // soup: no topology at all
    {
        std::vector<V> w;
        const unsigned int k = 3 * (1 + rnd() % 60);
        for (unsigned int j = 0; j < k; j++)
            w.push_back(v[rnd() % 200]);
        if (!create(input(w), layout(), back, f))
            continue;
        const auto was = soup(back, back.levels[0].indices, false);
        so.flags = static_cast<int>(rnd() % 32);
        so.triangles = rnd() % 20;
        check(buildLevels(back, 3, 0.5, so, o.levels, f), "soup");
        optimize(back, 7, 1.05f);
        const std::vector<unsigned int> t = strip(back, back.levels[0]);
        check(soup(back, t, true) == was, "soup as a strip");
    }
    Layout w = layout();
    for (const Layout& bad : {Layout(), Layout{36, {}}, Layout{35, w.attributes}, Layout{32, w.attributes}, Layout{36, {{Position, Float3, 0}, {Normal, Float3, 8}}}, Layout{36, {{Position, Float4, 0}}}})
        check(!create(input(v), bad, back, f) && f.code == InvalidArgument, "a wrong layout");
    std::printf("%d passed, %d failed\n", passed, failed);
    return failed != 0;
}
