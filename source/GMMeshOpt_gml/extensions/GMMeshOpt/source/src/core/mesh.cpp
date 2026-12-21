// Making, ordering, simplifying, rounding and packing. Files and raw data are in codec.cpp
#include "gmmeshopt_names.h"
#include "meshoptimizer.h"

#include "shared.h"
#include "mesh.h"

#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstring>
#include <utility>

namespace gmmeshopt
{

namespace
{

float rounded(float v) { return std::floor(v + 0.5f); }

float floatAt(const unsigned char* p)
{
    float v;
    std::memcpy(&v, p, 4);
    return v;
}
void put(unsigned char* p, float v) { std::memcpy(p, &v, 4); }

// Merges equal vertices; positions, if there are any, follow. Triangles without a surface go
void merge(Mesh& m)
{
    const std::size_t stride = static_cast<std::size_t>(m.layout.stride);
    std::vector<unsigned int> remap(m.count);
    const std::size_t n = meshopt_generateVertexRemap(remap.data(), nullptr, m.count, m.bytes.data(), m.count, stride);
    std::vector<unsigned char> bytes(n * stride);
    meshopt_remapVertexBuffer(bytes.data(), m.bytes.data(), m.count, stride, remap.data());
    m.bytes.swap(bytes);
    std::vector<float> positions(n * 3);
    meshopt_remapVertexBuffer(positions.data(), m.positions.data(), m.count, 12, remap.data());
    m.positions.swap(positions);
    m.count = n;
    for (Level& l : m.levels)
    {
        std::size_t to = 0;
        for (std::size_t i = 0; i + 2 < l.indices.size(); i += 3)
        {
            const unsigned int a = remap[l.indices[i]], b = remap[l.indices[i + 1]], c = remap[l.indices[i + 2]];
            if (a == b || b == c || a == c)
                continue;
            l.indices[to] = a;
            l.indices[to + 1] = b;
            l.indices[to + 2] = c;
            to += 3;
        }
        if (&l == &m.levels[0])
            m.dropped += (l.indices.size() - to) / 3;
        l.indices.resize(to);
    }
}

// Coarsest level first, so that it needs only the front part of the vertices. Vertices that no level uses go
void orderVertices(Mesh& m)
{
    std::vector<unsigned int> all;
    std::size_t total = 0;
    for (const Level& l : m.levels)
        total += l.indices.size();
    if (total == 0)
        return;
    all.reserve(total);
    for (std::size_t i = m.levels.size(); i-- > 0;)
        all.insert(all.end(), m.levels[i].indices.begin(), m.levels[i].indices.end());
    std::vector<unsigned int> remap(m.count);
    const std::size_t n = meshopt_optimizeVertexFetchRemap(remap.data(), all.data(), all.size(), m.count);
    const std::size_t stride = static_cast<std::size_t>(m.layout.stride);
    std::vector<unsigned char> bytes(n * stride);
    std::vector<float> positions(n * 3);
    meshopt_remapVertexBuffer(bytes.data(), m.bytes.data(), m.count, stride, remap.data());
    meshopt_remapVertexBuffer(positions.data(), m.positions.data(), m.count, 12, remap.data());
    m.bytes.swap(bytes);
    m.positions.swap(positions);
    m.count = n;
    for (Level& l : m.levels)
        if (!l.indices.empty())
            meshopt_remapIndexBuffer(l.indices.data(), l.indices.data(), l.indices.size(), remap.data());
}

float extent(const Mesh& m)
{
    float e = 0;
    for (int k = 0; k < 3; k++)
        e = std::max(e, m.high[k] - m.low[k]);
    return e;
}

// The first vertex at the same place, for each vertex
std::vector<unsigned int> places(const Mesh& m)
{
    std::vector<unsigned int> same(m.count);
    meshopt_generatePositionRemap(same.data(), m.positions.data(), m.count, 12);
    return same;
}

using Edge = std::pair<unsigned int, unsigned int>;
// Every edge of every triangle, by place, sorted: seams are no borders
std::vector<Edge> allEdges(const std::vector<unsigned int>& indices, const std::vector<unsigned int>& same)
{
    std::vector<Edge> e;
    e.reserve(indices.size());
    for (std::size_t i = 0; i < indices.size(); i++)
    {
        const unsigned int a = same[indices[i]], b = same[indices[i % 3 == 2 ? i - 2 : i + 1]];
        if (a != b)
            e.emplace_back(std::min(a, b), std::max(a, b));
    }
    std::sort(e.begin(), e.end());
    return e;
}

} // namespace

void measure(Mesh& m)
{
    for (int k = 0; k < 3; k++)
    {
        float lo = m.count ? FLT_MAX : 0.f, hi = m.count ? -FLT_MAX : 0.f;
        for (std::size_t i = 0; i < m.count; i++)
        {
            lo = std::min(lo, m.positions[i * 3 + k]);
            hi = std::max(hi, m.positions[i * 3 + k]);
        }
        m.low[k] = lo;
        m.high[k] = hi;
    }
}

bool readPositions(Mesh& m, Fail& f)
{
    const Attribute* a = m.layout.find(Position);
    const std::size_t parts = a->type == Float2 ? 2 : 3;
    m.positions.assign(m.count * 3, 0.f);
    for (std::size_t i = 0; i < m.count; i++)
        for (std::size_t k = 0; k < parts; k++)
        {
            const float v = floatAt(&m.bytes[i * m.layout.stride + a->offset + k * 4]);
            if (!std::isfinite(v) || std::fabs(v) > 1e15f)
                return f.set(InvalidData, "vertex " + std::to_string(i) + " has a position that is no usable number");
            m.positions[i * 3 + k] = v;
        }
    measure(m);
    return true;
}

unsigned int indexAt(const unsigned char* p, int size, std::size_t i)
{
    if (size == 2)
    {
        std::uint16_t v;
        std::memcpy(&v, p + i * 2, 2);
        return v;
    }
    std::uint32_t v;
    std::memcpy(&v, p + i * 4, 4);
    return v;
}

const Attribute* Layout::find(int kind) const
{
    for (const Attribute& a : attributes)
        if (a.kind == kind)
            return &a;
    return nullptr;
}

bool Layout::check(Fail& f) const
{
    if (stride < 4 || stride > 256 || stride % 4 != 0)
        return f.set(InvalidArgument, "a vertex must have 4 to 256 bytes, in steps of 4");
    int positions = 0;
    std::uint64_t used = 0;
    for (const Attribute& a : attributes)
    {
        if (a.kind < Position || a.kind > Other || a.type < Float1 || a.type > Bytes4)
            return f.set(InvalidArgument, "the layout has an attribute of an unknown kind or type");
        if (a.offset < 0 || a.offset % 4 != 0 || a.offset + typeSize(a.type) > stride)
            return f.set(InvalidArgument, "an attribute of the layout lies outside the vertex");
        for (int i = a.offset / 4; i < (a.offset + typeSize(a.type)) / 4; i++)
        {
            if (used >> i & 1)
                return f.set(InvalidArgument, "two attributes of the layout share bytes");
            used |= std::uint64_t{1} << i;
        }
        if (a.kind == Position)
        {
            positions++;
            if (a.type != Float2 && a.type != Float3)
                return f.set(InvalidArgument, "positions must be 2 or 3 floats. The vertices of a packed mesh can't be read again");
        }
        if (a.kind == Normal && a.type != Float3)
            return f.set(InvalidArgument, "normals must be 3 floats: give anything else as MeshoptAttribute.Other");
        if (a.kind == Texcoord && a.type != Float2)
            return f.set(InvalidArgument, "texture coordinates must be 2 floats: give anything else as MeshoptAttribute.Other");
        if (a.kind == Colour && a.type != Bytes4)
            return f.set(InvalidArgument, "colours must be 4 bytes: give anything else as MeshoptAttribute.Other");
    }
    if (positions != 1)
        return f.set(InvalidArgument, "the layout must have one position");
    return true;
}

bool create(const Input& in, const Layout& layout, Mesh& out, Fail& f)
{
    if (!layout.check(f))
        return false;
    const std::size_t given = in.indices ? in.indexCount : in.count;
    if (in.count > kMost || given > kMost || in.count > kMostBytes / static_cast<std::size_t>(layout.stride))
        return f.set(InvalidArgument, "the mesh is too large");
    if (in.count == 0 || given < 3)
        return f.set(InvalidData, "there are no triangles in it");
    if (!in.strip && given % 3 != 0)
        return f.set(InvalidData, "a list of triangles needs 3 corners for each: " + std::to_string(given) + " can't be divided by 3");
    out = Mesh();
    out.layout = layout;
    out.count = out.sourceVertices = in.count;
    out.levels.resize(1);
    std::vector<unsigned int> indices(given);
    for (std::size_t i = 0; i < given; i++)
    {
        indices[i] = in.indices ? indexAt(in.indices, in.indexSize, i) : static_cast<unsigned int>(i);
        if (indices[i] >= in.count)
            return f.set(InvalidData, "index " + std::to_string(i) + " points behind the last vertex");
    }
    if (in.strip)
    {
        std::vector<unsigned int> list(meshopt_unstripifyBound(given));
        list.resize(meshopt_unstripify(list.data(), indices.data(), given, ~0u));
        indices.swap(list);
    }
    out.levels[0].indices.swap(indices);
    out.bytes.assign(in.vertices, in.vertices + in.count * layout.stride);
    if (!readPositions(out, f))
        return false;
    merge(out);
    if (out.levels[0].indices.empty())
        return f.set(InvalidData, "every triangle in it has two equal corners");
    return true;
}

void optimize(Mesh& m, int what, float threshold)
{
    for (Level& l : m.levels)
    {
        if (l.indices.empty())
            continue;
        if (what & (OptimizeCache | OptimizeOverdraw)) // the second needs the first
            meshopt_optimizeVertexCache(l.indices.data(), l.indices.data(), l.indices.size(), m.count);
        if (what & OptimizeOverdraw)
            meshopt_optimizeOverdraw(l.indices.data(), l.indices.data(), l.indices.size(), m.positions.data(), m.count, 12, threshold);
    }
    if (what & OptimizeFetch)
        orderVertices(m);
}

bool simplify(const Mesh& m, const std::vector<unsigned int>& from, const SimplifyOptions& o, Level& out, Fail& f)
{
    if (m.packing.on)
        return f.set(NotPossible, "a packed mesh can't be simplified: build the levels first, then pack");
    std::size_t target = 0;
    if (o.triangles >= static_cast<double>(from.size() / 3))
        target = from.size();
    else if (o.triangles > 0)
        target = static_cast<std::size_t>(o.triangles) * 3;
    const float scale = meshopt_simplifyScale(m.positions.data(), m.count, 12);
    if (!(scale > 0))
        return f.set(NotPossible, "the mesh has no size");
    const double relative = o.error / static_cast<double>(scale);
    const float limit = o.error < 0 || relative > 1e6 ? FLT_MAX : static_cast<float>(relative);
    out.indices.resize(from.size());
    float error = 0;
    std::size_t n;
    if (o.flags & Sloppy)
    {
        std::vector<unsigned char> lock;
        if (o.flags & LockBorder)
        {
            const std::vector<unsigned int> same = places(m);
            const std::vector<Edge> e = allEdges(from, same);
            std::vector<unsigned char> at(m.count, 0);
            for (std::size_t i = 0; i < e.size();)
            {
                std::size_t j = i + 1;
                while (j < e.size() && e[j] == e[i])
                    j++;
                if (j == i + 1) // one triangle only
                    at[e[i].first] = at[e[i].second] = 1;
                i = j;
            }
            lock.resize(m.count);
            for (std::size_t i = 0; i < m.count; i++)
                lock[i] = at[same[i]];
        }
        n = meshopt_simplifySloppy(out.indices.data(), from.data(), from.size(), m.positions.data(), m.count, 12,
            lock.empty() ? nullptr : lock.data(), target, std::min(limit, 1.f), &error);
    }
    else
    {
        unsigned int options = meshopt_SimplifyErrorClamped;
        if (o.flags & LockBorder)
            options |= meshopt_SimplifyLockBorder;
        if (o.flags & Prune)
            options |= meshopt_SimplifyPrune;
        if (o.flags & Regular)
            options |= meshopt_SimplifyRegularize;
        if (o.flags & Permissive)
            options |= meshopt_SimplifyPermissive;
        std::vector<float> values, weights;
        std::vector<const Attribute*> used;
        for (const Attribute& a : m.layout.attributes)
        {
            const float w = a.kind == Normal ? o.normal : a.kind == Colour ? o.colour : a.kind == Texcoord ? o.texcoord : 0;
            const std::size_t parts = a.kind == Colour ? 4 : static_cast<std::size_t>(a.type);
            if (!(w > 0) || weights.size() + parts > 32)
                continue;
            used.push_back(&a);
            weights.insert(weights.end(), parts, w);
        }
        if (!weights.empty())
        {
            values.reserve(m.count * weights.size());
            for (std::size_t i = 0; i < m.count; i++)
                for (const Attribute* a : used)
                {
                    const unsigned char* p = &m.bytes[i * m.layout.stride + a->offset];
                    const int parts = a->kind == Colour ? 4 : a->type;
                    for (int k = 0; k < parts; k++)
                    {
                        const float v = a->kind == Colour ? static_cast<float>(p[k]) / 255.f : floatAt(p + k * 4);
                        values.push_back(std::isfinite(v) ? std::max(-1e6f, std::min(v, 1e6f)) : 0.f);
                    }
                }
        }
        // Seams of texture coordinates stay, also in the mode that crosses other seams
        std::vector<unsigned char> lock;
        if (o.flags & Permissive)
        {
            const std::vector<unsigned int> same = places(m);
            const std::size_t stride = static_cast<std::size_t>(m.layout.stride);
            lock.assign(m.count, 0);
            for (const Attribute& a : m.layout.attributes)
                if (a.kind == Texcoord)
                    for (std::size_t i = 0; i < m.count; i++)
                        if (same[i] != i && std::memcmp(&m.bytes[i * stride + a.offset], &m.bytes[same[i] * stride + a.offset], 8) != 0)
                            lock[i] = meshopt_SimplifyVertex_Protect;
        }
        n = meshopt_simplifyWithAttributes(out.indices.data(), from.data(), from.size(), m.positions.data(), m.count, 12,
            values.empty() ? nullptr : values.data(), weights.size() * 4, weights.empty() ? nullptr : weights.data(), weights.size(),
            lock.empty() ? nullptr : lock.data(), target, limit, options, &error);
    }
    out.indices.resize(n);
    out.error = error * scale;
    if (n > 0)
        meshopt_optimizeVertexCache(out.indices.data(), out.indices.data(), n, m.count);
    return true;
}

bool buildLevels(const Mesh& m, int count, double ratio, const SimplifyOptions& given, std::vector<Level>& out, Fail& f, const std::atomic<bool>* stop)
{
    out.clear();
    // Every level starts from the full mesh. From the one before it would be faster, but errors would add up
    const std::vector<unsigned int>& full = m.levels[0].indices;
    std::size_t before = full.size();
    double aim = static_cast<double>(before / 3);
    float error = 0;
    for (int i = 0; i < count; i++)
    {
        if (stop && *stop)
            return f.set(InvalidHandle, "the mesh was destroyed, or the game ended");
        aim *= ratio;
        SimplifyOptions o = given;
        o.triangles = std::max(1.0, std::floor(aim));
        Level l;
        if (!simplify(m, full, o, l, f))
            return false;
        // less than a tenth fewer triangles: not worth a level
        if (l.indices.empty() || static_cast<double>(l.indices.size()) > static_cast<double>(before) * 0.9)
            break;
        before = l.indices.size();
        error = l.error = std::max(error, l.error); // a coarser level never counts as a better one
        out.push_back(std::move(l));
    }
    return true;
}

bool quantize(Mesh& m, int positionBits, int normalBits, int texcoordBits, int otherBits, Fail& f)
{
    if (m.packing.on)
        return f.set(NotPossible, "the mesh is packed: its numbers are rounded already");
    const auto ok = [](int b) { return b == 0 || (b >= 2 && b <= 23); };
    if (!ok(positionBits) || !ok(normalBits) || !ok(texcoordBits) || !ok(otherBits))
        return f.set(InvalidArgument, "bits must be 2 to 23, or 0 for no change");
    // A step that is a power of two: every multiple of it is an exact float
    float step = 0;
    const float size = extent(m);
    if (positionBits > 0 && size > 0)
    {
        int e = 0;
        std::frexp(size, &e); // size < 2^e
        step = std::ldexp(1.f, e - positionBits);
    }
    for (const Attribute& a : m.layout.attributes)
    {
        const int bits = a.kind == Position ? positionBits : a.kind == Normal ? normalBits : a.kind == Texcoord ? texcoordBits : otherBits;
        if (bits == 0 || a.type == Bytes4 || (a.kind == Position && !(step > 0)))
            continue;
        const float grid = a.kind == Position ? step : std::ldexp(1.f, a.kind == Normal ? 1 - bits : -bits);
        for (std::size_t i = 0; i < m.count; i++)
            for (int k = 0; k < a.type; k++)
            {
                unsigned char* p = &m.bytes[i * m.layout.stride + a.offset + k * 4];
                const float v = floatAt(p);
                if (!std::isfinite(v))
                    continue;
                if (a.kind == Other)
                    put(p, meshopt_quantizeFloat(v, bits));
                else if (std::fabs(v / grid) < 8388608.f) // larger ones have no digits below the step
                    put(p, rounded(v / grid) * grid + 0.f); // + 0: no -0
            }
    }
    if (!readPositions(m, f))
        return false;
    merge(m);
    return true;
}

bool pack(const Mesh& m, Mesh& out, Fail& f)
{
    if (m.packing.on)
        return f.set(NotPossible, "the mesh is packed already");
    out = Mesh();
    out.levels = m.levels;
    out.count = m.count;
    out.sourceVertices = m.sourceVertices;
    out.dropped = m.dropped;
    out.packing.on = true;
    // One scale for all axes: no surprises for whoever scales the model
    float size = extent(m);
    if (!(size > 0))
        size = 1;
    out.packing.scale = size;
    for (int k = 0; k < 3; k++)
        out.packing.low[k] = m.low[k];
    float lo[2] = {FLT_MAX, FLT_MAX}, hi[2] = {-FLT_MAX, -FLT_MAX};
    const std::size_t stride = static_cast<std::size_t>(m.layout.stride);
    for (const Attribute& a : m.layout.attributes)
        if (a.kind == Texcoord)
            for (std::size_t i = 0; i < m.count; i++)
                for (int k = 0; k < 2; k++)
                {
                    const float v = floatAt(&m.bytes[i * stride + a.offset + k * 4]);
                    if (!std::isfinite(v) || std::fabs(v) > 1e6f)
                        return f.set(InvalidData, "a texture coordinate is no usable number");
                    lo[k] = std::min(lo[k], v);
                    hi[k] = std::max(hi[k], v);
                }
    for (int k = 0; k < 2; k++)
        if (lo[k] <= hi[k])
        {
            out.packing.uvLow[k] = lo[k];
            out.packing.uvScale[k] = hi[k] > lo[k] ? hi[k] - lo[k] : 1;
        }

    // 4 bytes: x and y. 4 bytes: z and the normal. Then the others in their order; a texture coordinate takes 4 bytes
    out.layout.attributes.push_back({Position, Bytes4, 0});
    out.layout.attributes.push_back({Normal, Bytes4, 4});
    int at = 8;
    const Attribute* normal = m.layout.find(Normal);
    std::vector<const Attribute*> rest;
    for (const Attribute& a : m.layout.attributes)
    {
        if (a.kind == Position || &a == normal)
            continue;
        const int type = a.kind == Texcoord ? static_cast<int>(Bytes4) : a.type;
        out.layout.attributes.push_back({a.kind, type, at});
        rest.push_back(&a);
        at += typeSize(type);
    }
    out.layout.stride = at;
    out.bytes.assign(m.count * static_cast<std::size_t>(at), 0);
    const auto sixteen = [](unsigned char* p, float v) {
        const int n = static_cast<int>(rounded(std::max(0.f, std::min(v, 1.f)) * 65535.f));
        p[0] = static_cast<unsigned char>(n & 255);
        p[1] = static_cast<unsigned char>(n >> 8);
    };
    for (std::size_t i = 0; i < m.count; i++)
    {
        const unsigned char* s = &m.bytes[i * stride];
        unsigned char* d = &out.bytes[i * static_cast<std::size_t>(at)];
        for (int k = 0; k < 3; k++)
            sixteen(d + k * 2, (m.positions[i * 3 + k] - m.low[k]) / size);
        // The normal as a point on an octahedron that is unfolded to a square
        float n[3] = {0, 0, 1};
        if (normal)
            for (int k = 0; k < 3; k++)
            {
                const float v = floatAt(s + normal->offset + k * 4);
                n[k] = std::isfinite(v) ? std::max(-1e6f, std::min(v, 1e6f)) : 0.f;
            }
        const float sum = std::fabs(n[0]) + std::fabs(n[1]) + std::fabs(n[2]);
        float x = sum > 0 ? n[0] / sum : 0.f, y = sum > 0 ? n[1] / sum : 0.f;
        if (n[2] < 0)
        {
            const float u = (1.f - std::fabs(y)) * (x >= 0 ? 1.f : -1.f), v = (1.f - std::fabs(x)) * (y >= 0 ? 1.f : -1.f);
            x = u;
            y = v;
        }
        d[6] = static_cast<unsigned char>(rounded((x * 0.5f + 0.5f) * 254.f)); // 254: 0 has a value of its own, 127
        d[7] = static_cast<unsigned char>(rounded((y * 0.5f + 0.5f) * 254.f));
        for (std::size_t j = 0; j < rest.size(); j++)
        {
            const Attribute& to = out.layout.attributes[j + 2];
            if (rest[j]->kind == Texcoord)
                for (int k = 0; k < 2; k++)
                    sixteen(d + to.offset + k * 2, (floatAt(s + rest[j]->offset + k * 4) - out.packing.uvLow[k]) / out.packing.uvScale[k]);
            else
                std::memcpy(d + to.offset, s + rest[j]->offset, static_cast<std::size_t>(typeSize(to.type)));
        }
    }
    unpackPositions(out);
    merge(out);
    return true;
}

void unpackPositions(Mesh& m)
{
    m.positions.resize(m.count * 3);
    for (std::size_t i = 0; i < m.count; i++)
        for (std::size_t k = 0; k < 3; k++)
        {
            const unsigned char* d = &m.bytes[i * m.layout.stride + k * 2];
            m.positions[i * 3 + k] = static_cast<float>(d[0] + d[1] * 256) / 65535.f * m.packing.scale + m.packing.low[k];
        }
    measure(m);
}

std::size_t usedVertices(const Mesh& m, const Level& l)
{
    std::vector<unsigned char> used(m.count, 0);
    std::size_t n = 0;
    for (const unsigned int i : l.indices)
        if (!used[i])
        {
            used[i] = 1;
            n++;
        }
    return n;
}

std::vector<unsigned int> strip(const Mesh& m, const Level& l)
{
    if (l.indices.empty())
        return {};
    std::vector<unsigned int> order(l.indices.size()), out(meshopt_stripifyBound(l.indices.size()));
    meshopt_optimizeVertexCacheStrip(order.data(), l.indices.data(), l.indices.size(), m.count);
    out.resize(meshopt_stripify(out.data(), order.data(), order.size(), m.count, 0));
    return out;
}

std::vector<unsigned int> edges(const Mesh& m, const Level& l)
{
    std::vector<Edge> e = allEdges(l.indices, places(m));
    e.erase(std::unique(e.begin(), e.end()), e.end());
    std::vector<unsigned int> out;
    out.reserve(e.size() * 2);
    for (const Edge& p : e)
    {
        out.push_back(p.first);
        out.push_back(p.second);
    }
    return out;
}

Stats analyze(const Mesh& m, const Level& l)
{
    Stats s;
    s.triangles = static_cast<double>(l.indices.size() / 3);
    s.vertices = static_cast<double>(usedVertices(m, l));
    if (l.indices.empty())
        return s;
    s.stripVertices = static_cast<double>(strip(m, l).size());
    const auto cache = meshopt_analyzeVertexCache(l.indices.data(), l.indices.size(), m.count, 16, 0, 0);
    s.transformsPerTriangle = static_cast<double>(cache.acmr);
    s.transformsPerVertex = static_cast<double>(cache.atvr);
    s.overdraw = static_cast<double>(meshopt_analyzeOverdraw(l.indices.data(), l.indices.size(), m.positions.data(), m.count, 12).overdraw);
    s.overfetch = static_cast<double>(meshopt_analyzeVertexFetch(l.indices.data(), l.indices.size(), m.count, static_cast<std::size_t>(m.layout.stride)).overfetch);
    return s;
}

} // namespace gmmeshopt
