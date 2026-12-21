// The file format of the extension, and the raw formats of meshoptimizer.
//
// The file, all numbers little-endian:
//   "GMMO", u32 version (1), u32 bytes in all, u32 crc32 of everything behind it,
//   u32 stride, attributes, vertices, levels, vertices that came in, triangles that were dropped, packed (0 or 1),
//   f32 low[3], scale, uvLow[2], uvScale[2]
//   per attribute: u8 kind, u8 type, u16 offset
//   per level: u32 indices, f32 error, u32 bytes
//   u32 bytes of the vertices, the vertices, then the levels, in meshoptimizer's formats
#include "gmmeshopt_names.h"
#include "meshoptimizer.h"

#include "shared.h"
#include "mesh.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace gmmeshopt
{

namespace
{

constexpr std::size_t kHead = 16;

struct Writer
{
    std::vector<unsigned char>& out;
    void u8(unsigned int v) { out.push_back(static_cast<unsigned char>(v & 255)); }
    void u16(unsigned int v)
    {
        u8(v);
        u8(v >> 8);
    }
    void u32(std::size_t v)
    {
        u16(static_cast<unsigned int>(v & 65535));
        u16(static_cast<unsigned int>(v >> 16 & 65535));
    }
    void f32(float v)
    {
        std::uint32_t n;
        std::memcpy(&n, &v, 4);
        u32(n);
    }
    void add(const std::vector<unsigned char>& v) { out.insert(out.end(), v.begin(), v.end()); }
};

struct Reader
{
    const unsigned char* p;
    std::size_t n, at;
    bool good = true;
    unsigned int u8()
    {
        if (at >= n)
        {
            good = false;
            return 0;
        }
        return p[at++];
    }
    unsigned int u16()
    {
        const unsigned int a = u8();
        return a | u8() << 8;
    }
    std::uint32_t u32()
    {
        const std::uint32_t a = u16();
        return a | static_cast<std::uint32_t>(u16()) << 16;
    }
    float f32()
    {
        const std::uint32_t v = u32();
        float f;
        std::memcpy(&f, &v, 4);
        if (!std::isfinite(f))
            good = false;
        return f;
    }
    const unsigned char* bytes(std::size_t size)
    {
        if (!good || size > n - at)
        {
            good = false;
            return nullptr;
        }
        at += size;
        return p + at - size;
    }
};

std::vector<unsigned char> packVertices(const void* p, std::size_t count, std::size_t stride)
{
    std::vector<unsigned char> v(meshopt_encodeVertexBufferBound(count, stride));
    v.resize(meshopt_encodeVertexBufferLevel(v.data(), v.size(), p, count, stride, 3, 1));
    return v;
}

std::vector<std::uint32_t> crcTable()
{
    std::vector<std::uint32_t> t(256);
    for (std::uint32_t i = 0; i < 256; i++)
    {
        std::uint32_t c = i;
        for (int k = 0; k < 8; k++)
            c = c & 1 ? 0xEDB88320u ^ (c >> 1) : c >> 1;
        t[i] = c;
    }
    return t;
}

} // namespace

std::uint32_t crc32(const unsigned char* p, std::size_t n)
{
    static const std::vector<std::uint32_t> table = crcTable();
    std::uint32_t c = 0xFFFFFFFFu;
    for (std::size_t i = 0; i < n; i++)
        c = table[(c ^ p[i]) & 255] ^ (c >> 8);
    return c ^ 0xFFFFFFFFu;
}

bool encode(const Mesh& m, std::vector<unsigned char>& out, Fail& f)
{
    out.clear();
    Writer w{out};
    for (const char c : {'G', 'M', 'M', 'O'})
        w.u8(static_cast<unsigned char>(c));
    w.u32(1);
    w.u32(0); // both filled in at the end
    w.u32(0);
    w.u32(static_cast<std::size_t>(m.layout.stride));
    w.u32(m.layout.attributes.size());
    w.u32(m.count);
    w.u32(m.levels.size());
    w.u32(m.sourceVertices);
    w.u32(m.dropped);
    w.u32(m.packing.on ? 1 : 0);
    for (const float v : m.packing.low)
        w.f32(v);
    w.f32(m.packing.scale);
    for (const float v : m.packing.uvLow)
        w.f32(v);
    for (const float v : m.packing.uvScale)
        w.f32(v);
    for (const Attribute& a : m.layout.attributes)
    {
        w.u8(static_cast<unsigned int>(a.kind));
        w.u8(static_cast<unsigned int>(a.type));
        w.u16(static_cast<unsigned int>(a.offset));
    }
    std::vector<std::vector<unsigned char>> levels;
    for (const Level& l : m.levels)
    {
        std::vector<unsigned char> v(meshopt_encodeIndexBufferBound(l.indices.size(), m.count));
        v.resize(meshopt_encodeIndexBuffer(v.data(), v.size(), l.indices.data(), l.indices.size()));
        w.u32(l.indices.size());
        w.f32(l.error);
        w.u32(v.size());
        levels.push_back(std::move(v));
    }
    const std::vector<unsigned char> vertices = packVertices(m.bytes.data(), m.count, static_cast<std::size_t>(m.layout.stride));
    w.u32(vertices.size());
    w.add(vertices);
    for (const std::vector<unsigned char>& l : levels)
        w.add(l);
    if (out.size() > kMostBytes)
        return f.set(NotPossible, "the mesh is too large for one file");
    std::vector<unsigned char> head;
    Writer h{head};
    h.u32(out.size());
    h.u32(crc32(out.data() + kHead, out.size() - kHead));
    std::copy(head.begin(), head.end(), out.begin() + 8);
    return true;
}

bool decode(const unsigned char* p, std::size_t n, Mesh& out, Fail& f)
{
    const auto damaged = [&f](const char* why) { return f.set(DamagedData, std::string("this mesh data is damaged: ") + why); };
    if (n < kHead || std::memcmp(p, "GMMO", 4) != 0)
        return f.set(InvalidData, "this is not data of meshopt_mesh_save");
    Reader r{p, n, 4};
    if (r.u32() != 1)
        return f.set(InvalidData, "this mesh data has a version that GMMeshOpt doesn't know");
    const std::size_t all = r.u32();
    if (all < kHead || all > n)
        return damaged("its end is missing");
    r.n = all; // the buffer may be longer
    if (r.u32() != crc32(p + kHead, all - kHead))
        return damaged("its checksum is wrong");
    out = Mesh();
    const std::uint32_t stride = r.u32(), attributes = r.u32();
    out.count = r.u32();
    const std::uint32_t levels = r.u32();
    out.sourceVertices = r.u32();
    out.dropped = r.u32();
    out.packing.on = r.u32() != 0;
    for (float& v : out.packing.low)
        v = r.f32();
    out.packing.scale = r.f32();
    for (float& v : out.packing.uvLow)
        v = r.f32();
    for (float& v : out.packing.uvScale)
        v = r.f32();
    if (!r.good || stride < 4 || stride > 256 || stride % 4 != 0 || attributes > 64 || levels < 1 || levels > kMostLevels || out.count < 3 || out.count > kMost)
        return damaged("impossible numbers");
    out.layout.stride = static_cast<int>(stride);
    for (std::uint32_t i = 0; i < attributes; i++)
    {
        Attribute a;
        a.kind = static_cast<int>(r.u8());
        a.type = static_cast<int>(r.u8());
        a.offset = static_cast<int>(r.u16());
        if (!r.good || a.kind > Other || a.type < Float1 || a.type > Bytes4 || a.offset + typeSize(a.type) > out.layout.stride)
            return damaged("impossible attributes");
        out.layout.attributes.push_back(a);
    }
    Fail ignored;
    if (out.packing.on ? stride < 8 : !out.layout.check(ignored))
        return damaged("impossible attributes");
    std::vector<std::size_t> sizes;
    std::size_t total = 0;
    for (std::uint32_t i = 0; i < levels; i++)
    {
        const std::size_t count = r.u32();
        Level l;
        l.error = r.f32();
        const std::size_t size = r.u32();
        // each triangle takes at least a byte, so that a small file can't ask for much memory
        if (!r.good || count % 3 != 0 || size > all || count / 3 > size || count > kMost || (total += count) > kMost)
            return damaged("impossible levels");
        l.indices.resize(count);
        out.levels.push_back(std::move(l));
        sizes.push_back(size);
    }
    // a byte of packed vertices gives about 1024 at most
    if (out.count > kMostBytes / stride || out.count * stride / 2048 > all)
        return damaged("impossible numbers");
    out.bytes.resize(out.count * stride);
    const std::size_t size = r.u32();
    const unsigned char* vertices = r.bytes(size);
    if (!vertices || meshopt_decodeVertexBuffer(out.bytes.data(), out.count, stride, vertices, size) != 0)
        return damaged("the vertices");
    for (std::size_t i = 0; i < levels; i++)
    {
        std::vector<unsigned int>& v = out.levels[i].indices;
        const unsigned char* from = r.bytes(sizes[i]);
        if (!from || (!v.empty() && meshopt_decodeIndexBuffer(v.data(), v.size(), 4, from, sizes[i]) != 0))
            return damaged("the triangles");
        for (const unsigned int k : v)
            if (k >= out.count)
                return damaged("a triangle points behind the last vertex");
    }
    if (!out.packing.on)
        return readPositions(out, ignored) || damaged("the positions");
    unpackPositions(out);
    return true;
}

bool encodeRaw(int codec, const unsigned char* p, std::size_t count, std::size_t size, std::vector<unsigned char>& out, Fail& f)
{
    if (count > kMost)
        return f.set(InvalidArgument, "too much data");
    if (codec == Vertices)
    {
        if (size < 4 || size > 256 || size % 4 != 0 || count > kMostBytes / size)
            return f.set(InvalidArgument, "a vertex must have 4 to 256 bytes, in steps of 4");
        out.resize(meshopt_encodeVertexBufferBound(count, size));
        out.resize(meshopt_encodeVertexBufferLevel(out.data(), out.size(), p, count, size, 2, 0)); // version 0: what EXT_meshopt_compression reads
        return true;
    }
    if (size != 2 && size != 4)
        return f.set(InvalidArgument, "an index has 2 or 4 bytes");
    if (codec == Triangles && count % 3 != 0)
        return f.set(InvalidArgument, "a list of triangles needs 3 indices for each");
    std::vector<unsigned int> v(count);
    unsigned int most = 0;
    for (std::size_t i = 0; i < count; i++)
    {
        v[i] = indexAt(p, static_cast<int>(size), i);
        most = std::max(most, v[i]);
    }
    const std::size_t vertices = static_cast<std::size_t>(most) + 1;
    if (vertices > kMost)
        return f.set(InvalidArgument, "an index is too large");
    if (codec == Triangles)
    {
        out.resize(meshopt_encodeIndexBufferBound(count, vertices));
        out.resize(meshopt_encodeIndexBuffer(out.data(), out.size(), v.data(), count));
    }
    else
    {
        out.resize(meshopt_encodeIndexSequenceBound(count, vertices));
        out.resize(meshopt_encodeIndexSequence(out.data(), out.size(), v.data(), count));
    }
    return true;
}

bool decodeRaw(int codec, int filter, const unsigned char* p, std::size_t n, std::size_t count, std::size_t size, std::vector<unsigned char>& out, Fail& f)
{
    if (count > kMost)
        return f.set(InvalidArgument, "too much data");
    if (codec == Vertices)
    {
        if (size < 4 || size > 256 || size % 4 != 0)
            return f.set(InvalidArgument, "a vertex must have 4 to 256 bytes, in steps of 4");
        if ((filter == Octahedral && size != 4 && size != 8) || (filter == Quaternion && size != 8))
            return f.set(InvalidArgument, "this filter needs vertices of 8 bytes (Octahedral: 4 or 8)");
        if (count > kMostBytes / size || count * size / 2048 > n)
            return f.set(DamagedData, "so little data can't hold so many vertices");
    }
    else if (size != 2 && size != 4)
        return f.set(InvalidArgument, "an index has 2 or 4 bytes");
    else if (filter != NoFilter)
        return f.set(InvalidArgument, "only vertices can have a filter");
    else if (codec == Triangles && count % 3 != 0)
        return f.set(InvalidArgument, "a list of triangles needs 3 indices for each");
    else if (count / 3 > n)
        return f.set(DamagedData, "so little data can't hold so many indices");
    out.assign(count * size, 0);
    if (count == 0)
        return true;
    int r;
    if (codec == Vertices)
        r = meshopt_decodeVertexBuffer(out.data(), count, size, p, n);
    else if (codec == Triangles)
        r = meshopt_decodeIndexBuffer(out.data(), count, size, p, n);
    else
        r = meshopt_decodeIndexSequence(out.data(), count, size, p, n);
    if (r != 0)
        return f.set(DamagedData, "the data is damaged, or count and size are not those it was packed with");
    if (filter == Octahedral)
        meshopt_decodeFilterOct(out.data(), count, size);
    else if (filter == Quaternion)
        meshopt_decodeFilterQuat(out.data(), count, size);
    else if (filter == Exponential)
        meshopt_decodeFilterExp(out.data(), count, size);
    return true;
}

} // namespace gmmeshopt
