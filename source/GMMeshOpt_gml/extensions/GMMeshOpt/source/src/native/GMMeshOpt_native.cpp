// GMMeshOpt extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMMeshOpt_native.h"

#include "mesh.h"
#include "web.h"

#include <cstring>
#include <deque>
#include <map>
#include <memory>
#include <new>
#include <optional>
#include <stdexcept>

#if !defined(__EMSCRIPTEN__)
#include <condition_variable>
#include <mutex>
#include <thread>
#endif

using namespace gmmeshopt;
using gm::wire::GMBuffer;
using gm::wire::GMFunction;

#define GMMESHOPT_VERSION "1.0.0"
#define MESHOPT_LIBRARY_VERSION "1.3"

namespace
{

constexpr double kExact = 9007199254740992.0; // whole numbers up to here are exact in GML
using MeshPtr = std::shared_ptr<Mesh>;

struct Job
{
    double id = 0;
    std::shared_ptr<const Mesh> mesh; // nobody changes it while the job is there
    int count = 0;
    double ratio = 0;
    SimplifyOptions options;
    std::optional<GMFunction> callback;
    std::atomic<bool> stop{false};
    // the result
    std::vector<Level> levels;
    Fail fail;
};
using JobPtr = std::shared_ptr<Job>;

struct Entry
{
    MeshPtr mesh;
    JobPtr job; // levels are being built
};

// Only the game's thread touches these
int gErrorCode = Ok;
std::string gError;
std::map<double, Entry> gMeshes;
double gNext = 1;
std::vector<unsigned char> gHeld;

int bad(int code, std::string message)
{
    gErrorCode = code;
    gError = std::move(message);
    return code;
}
int bad(const Fail& f) { return bad(f.code, f.message); }
int good(int value = Ok)
{
    gErrorCode = Ok;
    gError.clear();
    return value;
}
double good(double value)
{
    good();
    return value;
}

// Runs f; memory that runs out becomes an error
template <typename F> double careful(F&& f)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        return static_cast<double>(f());
    }
    catch (const std::bad_alloc&)
    {
        return bad(OutOfMemory, "not enough memory");
    }
    catch (const std::length_error&)
    {
        return bad(OutOfMemory, "not enough memory");
    }
#else
    return static_cast<double>(f());
#endif
}

// ---------------------------------------------------------------------------------------------------------------------
// Work in the background: one thread, one job after the other
// ---------------------------------------------------------------------------------------------------------------------

void work(Job& j)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        buildLevels(*j.mesh, j.count, j.ratio, j.options, j.levels, j.fail, &j.stop);
    }
    catch (const std::exception&)
    {
        j.fail.set(OutOfMemory, "not enough memory");
    }
#else
    buildLevels(*j.mesh, j.count, j.ratio, j.options, j.levels, j.fail, &j.stop);
#endif
}

#if !defined(__EMSCRIPTEN__)
void tell(const Job& j)
{
    j.callback->call(j.id, static_cast<double>(j.fail.code != Ok ? j.fail.code : static_cast<int>(j.levels.size())), j.fail.message);
}

std::mutex gMutex; // for the four below
std::condition_variable gWake;
std::deque<JobPtr> gWaiting, gFinished;
bool gQuit = false;
std::thread gThread;

void threadMain()
{
    for (;;)
    {
        JobPtr j;
        {
            std::unique_lock<std::mutex> lock(gMutex);
            gWake.wait(lock, [] { return gQuit || !gWaiting.empty(); });
            if (gWaiting.empty())
                return;
            j = gWaiting.front();
            gWaiting.pop_front();
        }
        work(*j);
        {
            // first the result, then the callback: it finds the levels in the mesh
            std::lock_guard<std::mutex> lock(gMutex);
            gFinished.push_back(j);
        }
        tell(*j);
    }
}
#endif

void take(const JobPtr& j)
{
    const auto it = gMeshes.find(j->id);
    if (it == gMeshes.end() || it->second.job != j)
        return;
    it->second.job.reset();
    j->mesh.reset();
    if (j->fail.code == Ok)
        for (Level& l : j->levels)
            it->second.mesh->levels.push_back(std::move(l));
}
// Puts finished levels into their meshes. Every function that looks at a mesh calls it
void collect()
{
#if !defined(__EMSCRIPTEN__)
    std::deque<JobPtr> done;
    {
        std::lock_guard<std::mutex> lock(gMutex);
        done.swap(gFinished);
    }
    for (const JobPtr& j : done)
        take(j);
#endif
}
void submit(const JobPtr& j)
{
#if defined(__EMSCRIPTEN__) // no threads: now, and the callback comes in the next frame as always
    work(*j);
    const std::size_t made = j->levels.size();
    take(j);
    j->callback->call(j->id, static_cast<double>(j->fail.code != Ok ? j->fail.code : static_cast<int>(made)), j->fail.message);
#else
    std::lock_guard<std::mutex> lock(gMutex);
    if (!gThread.joinable())
    {
        gQuit = false;
        gThread = std::thread(threadMain);
    }
    gWaiting.push_back(j);
    gWake.notify_one();
#endif
}

// ---------------------------------------------------------------------------------------------------------------------
// Arguments
// ---------------------------------------------------------------------------------------------------------------------

int whole(double v) { return v >= -2147483647.0 && v <= 2147483647.0 ? static_cast<int>(v) : -2147483647; }

Entry* entryOf(double v)
{
    collect();
    const auto it = gMeshes.find(v);
    if (it != gMeshes.end())
        return &it->second;
    bad(InvalidHandle, "no such mesh");
    return nullptr;
}
Mesh* meshOf(double v)
{
    Entry* e = entryOf(v);
    return e ? e->mesh.get() : nullptr;
}
// For functions that change it
Mesh* freeMeshOf(double v)
{
    Entry* e = entryOf(v);
    if (e && e->job)
    {
        bad(Busy, "levels of this mesh are being built in the background: wait for the callback");
        return nullptr;
    }
    return e ? e->mesh.get() : nullptr;
}
const Level* levelOf(const Mesh& m, double v)
{
    if (v >= 0 && v < static_cast<double>(m.levels.size()))
        return &m.levels[static_cast<std::size_t>(v)];
    bad(InvalidArgument, "the mesh has no such level: it has " + std::to_string(m.levels.size()));
    return nullptr;
}
double keep(Mesh&& m)
{
    const double id = gNext++;
    gMeshes[id].mesh = std::make_shared<Mesh>(std::move(m));
    return good(id);
}

struct Range
{
    unsigned char* p = nullptr;
    std::size_t n = 0;
};
// `size` bytes of a buffer from `offset`; size < 0 = to its end
bool rangeOf(const GMBuffer& b, double offset, double size, Range& r, const char* what)
{
    const auto total = static_cast<double>(b.length());
    if (!(offset >= 0) || offset > total || size != size)
        return bad(InvalidArgument, std::string("the offset is outside the buffer of the ") + what) == Ok;
    const double n = size < 0 ? total - offset : size;
    if (n > total - offset)
        return bad(BufferTooSmall, std::string("the buffer of the ") + what + " ends too early: it has " + std::to_string(static_cast<std::uint64_t>(b.length())) + " bytes") == Ok;
    r.p = reinterpret_cast<unsigned char*>(const_cast<std::byte*>(reinterpret_cast<const std::byte*>(b.data()))) + static_cast<std::size_t>(offset);
    r.n = static_cast<std::size_t>(n);
    return true;
}
// `count` things of `size` bytes; count < 0 = as many as there are
bool itemsOf(const GMBuffer& b, double offset, double count, double size, Range& r, std::size_t& n, const char* what)
{
    if (!(size >= 1) || size > 256 || count != count || count > kExact / 256)
        return bad(InvalidArgument, std::string("impossible count or size of the ") + what) == Ok;
    size = static_cast<double>(static_cast<int>(size));
    count = count < 0 ? -1 : static_cast<double>(static_cast<std::uint64_t>(count));
    if (!rangeOf(b, offset, count < 0 ? -1 : count * size, r, what))
        return false;
    n = count < 0 ? r.n / static_cast<std::size_t>(size) : static_cast<std::size_t>(count);
    r.n = n * static_cast<std::size_t>(size);
    return true;
}

bool layoutOf(const std::vector<double>& v, Layout& l)
{
    if (v.size() < 4 || v.size() % 3 != 1 || v.size() > 200)
        return bad(InvalidArgument, "this is no layout: make it with meshopt_layout_from_format or meshopt_layout_create") == Ok;
    l.stride = whole(v[0]);
    for (std::size_t i = 1; i < v.size(); i += 3)
        l.attributes.push_back({whole(v[i]), whole(v[i + 1]), whole(v[i + 2])});
    Fail f;
    if (l.check(f))
        return true;
    bad(f);
    return false;
}

bool optionsOf(double triangles, double error, double flags, const std::vector<double>& weights, SimplifyOptions& o)
{
    if (!(triangles >= 0) || error != error)
        return bad(InvalidArgument, "triangles must be 0 or more, and the error a number") == Ok;
    if (!(flags >= 0 && flags <= 31))
        return bad(InvalidArgument, "the flags must be values of MeshoptSimplify, added together") == Ok;
    if (weights.size() != 3)
        return bad(InvalidArgument, "there must be 3 weights") == Ok;
    for (const double w : weights)
        if (!(w >= 0 && w <= 10000))
            return bad(InvalidArgument, "a weight must be 0 to 10000") == Ok;
    o.triangles = triangles;
    o.error = error < 0 ? -1 : error;
    o.flags = whole(flags);
    o.normal = static_cast<float>(weights[0]);
    o.texcoord = static_cast<float>(weights[1]);
    o.colour = static_cast<float>(weights[2]);
    return true;
}
bool chainOk(const Mesh& m, double count, double ratio)
{
    if (!(count >= 1 && count <= 16))
        return bad(InvalidArgument, "1 to 16 levels can be built") == Ok;
    if (!(ratio > 0 && ratio <= 0.9))
        return bad(InvalidArgument, "the ratio must be above 0 and at most 0.9") == Ok;
    if (m.packing.on)
        return bad(NotPossible, "a packed mesh can't be simplified: build the levels first, then pack") == Ok;
    return true;
}

double held() { return good(static_cast<double>(gHeld.size())); }

double makeMesh(const GMBuffer& vertices, double offset, double count, const std::vector<double>& layout, bool strip, const GMBuffer* indices, double index_offset, double index_count, double index_type)
{
    Layout l;
    Range v, i;
    Input in;
    if (!layoutOf(layout, l) || !itemsOf(vertices, offset, count, l.stride, v, in.count, "vertices"))
        return gErrorCode;
    in.strip = strip;
    in.vertices = v.p;
    if (indices)
    {
        if (index_type != 2 && index_type != 4)
            return bad(InvalidArgument, "the index type must be MeshoptIndex.U16 or MeshoptIndex.U32");
        if (!itemsOf(*indices, index_offset, index_count, index_type, i, in.indexCount, "indices"))
            return gErrorCode;
        in.indices = i.p;
        in.indexSize = whole(index_type);
        webReading(i.p, i.n);
    }
    webReading(v.p, v.n);
    Mesh m;
    Fail f;
    return create(in, l, m, f) ? keep(std::move(m)) : bad(f);
}

} // namespace

// =====================================================================================================================
// General
// =====================================================================================================================

std::string meshopt_get_version() { return "GMMeshOpt " GMMESHOPT_VERSION; }
std::string meshopt_library_version() { return MESHOPT_LIBRARY_VERSION; }
bool meshopt_is_ready() { return true; }
std::int32_t meshopt_last_error_code() { return gErrorCode; }
std::string meshopt_last_error() { return gError; }
std::int32_t meshopt_get_mesh_count() { return static_cast<std::int32_t>(gMeshes.size()); }

void meshopt_shutdown()
{
    for (auto& e : gMeshes)
        if (e.second.job)
            e.second.job->stop = true;
#if !defined(__EMSCRIPTEN__)
    {
        std::lock_guard<std::mutex> lock(gMutex);
        gQuit = true;
        gWake.notify_one();
    }
    if (gThread.joinable())
        gThread.join();
    gFinished.clear();
#endif
    gMeshes.clear();
    std::vector<unsigned char>().swap(gHeld);
    good();
}

// =====================================================================================================================
// Meshes
// =====================================================================================================================

bool meshopt_mesh_exists(double mesh)
{
    good();
    return gMeshes.count(mesh) != 0;
}

std::int32_t meshopt_mesh_destroy(double mesh)
{
    Entry* e = entryOf(mesh);
    if (!e)
        return gErrorCode;
    if (e->job)
        e->job->stop = true;
    gMeshes.erase(mesh);
    return good();
}

double meshopt_mesh_copy(double mesh)
{
    return careful([&] {
        const Mesh* m = meshOf(mesh);
        return m ? keep(Mesh(*m)) : static_cast<double>(gErrorCode);
    });
}

std::optional<gm_structs::MeshoptInfo> meshopt_mesh_get_info(double mesh)
{
    const Entry* e = entryOf(mesh);
    if (!e)
        return std::nullopt;
    const Mesh& m = *e->mesh;
    gm_structs::MeshoptInfo r;
    r.vertices = static_cast<double>(m.count);
    r.stride = m.layout.stride;
    r.levels = static_cast<double>(m.levels.size());
    r.triangles = static_cast<double>(m.levels[0].indices.size() / 3);
    r.source_vertices = static_cast<double>(m.sourceVertices);
    r.dropped = static_cast<double>(m.dropped);
    r.busy = e->job != nullptr;
    r.packed = m.packing.on;
    for (const float* p : {m.low, m.high})
        r.bounds.insert(r.bounds.end(), p, p + 3);
    const Packing& k = m.packing;
    if (k.on)
    {
        r.unpack.insert(r.unpack.end(), k.low, k.low + 3);
        r.unpack.push_back(static_cast<double>(k.scale));
        r.unpack.insert(r.unpack.end(), k.uvLow, k.uvLow + 2);
        r.unpack.insert(r.unpack.end(), k.uvScale, k.uvScale + 2);
    }
    good();
    return r;
}

std::optional<gm_structs::MeshoptLevel> meshopt_mesh_get_level(double mesh, double level)
{
    const Mesh* m = meshOf(mesh);
    const Level* l = m ? levelOf(*m, level) : nullptr;
    if (!l)
        return std::nullopt;
    gm_structs::MeshoptLevel r;
    r.triangles = static_cast<double>(l->indices.size() / 3);
    r.vertices = static_cast<double>(usedVertices(*m, *l));
    r.error = static_cast<double>(l->error);
    good();
    return r;
}

std::optional<gm_structs::MeshoptStats> meshopt_mesh_get_stats(double mesh, double level)
{
    const Mesh* m = meshOf(mesh);
    const Level* l = m ? levelOf(*m, level) : nullptr;
    if (!l)
        return std::nullopt;
    const Stats s = analyze(*m, *l);
    const double corners = static_cast<double>(l->indices.size()), stride = m->layout.stride;
    gm_structs::MeshoptStats r;
    r.triangles = s.triangles;
    r.vertices = s.vertices;
    r.list_vertices = corners;
    r.strip_vertices = s.stripVertices;
    r.list_bytes = corners * stride;
    r.strip_bytes = s.stripVertices * stride;
    r.indexed_bytes = s.vertices * stride + corners * (s.vertices <= 65536 ? 2 : 4);
    r.transforms_per_triangle = s.transformsPerTriangle;
    r.transforms_per_vertex = s.transformsPerVertex;
    r.overdraw = s.overdraw;
    r.overfetch = s.overfetch;
    good();
    return r;
}

std::int32_t meshopt_mesh_level_count(double mesh)
{
    const Mesh* m = meshOf(mesh);
    return m ? good(static_cast<int>(m->levels.size())) : gErrorCode;
}

std::int32_t meshopt_mesh_remove_levels(double mesh, double from_level)
{
    Mesh* m = freeMeshOf(mesh);
    if (!m)
        return gErrorCode;
    if (!(from_level >= 1))
        return bad(InvalidArgument, "level 0 is the mesh itself: it can't be removed");
    if (from_level < static_cast<double>(m->levels.size()))
        m->levels.resize(static_cast<std::size_t>(from_level));
    return good();
}

double __meshopt_mesh_create(GMBuffer vertices, double offset, double count, const std::vector<double>& layout, bool strip)
{
    return careful([&] { return makeMesh(vertices, offset, count, layout, strip, nullptr, 0, 0, 0); });
}
double __meshopt_mesh_create_indexed(GMBuffer vertices, double offset, double count, const std::vector<double>& layout, GMBuffer indices, double index_offset, double index_count, double index_type, bool strip)
{
    return careful([&] { return makeMesh(vertices, offset, count, layout, strip, &indices, index_offset, index_count, index_type); });
}

std::int32_t __meshopt_mesh_optimize(double mesh, double what, double overdraw_threshold)
{
    return static_cast<std::int32_t>(careful([&] {
        Mesh* m = freeMeshOf(mesh);
        if (!m)
            return gErrorCode;
        if (!(what >= 1 && what <= 7))
            return bad(InvalidArgument, "give values of MeshoptOptimize, added together");
        if (!(overdraw_threshold >= 1 && overdraw_threshold <= 3))
            return bad(InvalidArgument, "the overdraw threshold must be 1 to 3");
        optimize(*m, whole(what), static_cast<float>(overdraw_threshold));
        return good();
    }));
}

std::int32_t __meshopt_mesh_add_level(double mesh, double from_level, double triangles, double error, double flags, const std::vector<double>& weights)
{
    return static_cast<std::int32_t>(careful([&] {
        Mesh* m = freeMeshOf(mesh);
        const Level* from = m ? levelOf(*m, from_level) : nullptr;
        SimplifyOptions o;
        if (!from || !optionsOf(triangles, error, flags, weights, o))
            return gErrorCode;
        if (m->levels.size() >= 32)
            return bad(NotPossible, "a mesh has at most 32 levels");
        Level l;
        Fail f;
        if (!simplify(*m, from->indices, o, l, f))
            return bad(f);
        if (l.indices.empty())
            return bad(NotPossible, "nothing would be left of the mesh");
        l.error += from->error;
        m->levels.push_back(std::move(l));
        return good(static_cast<int>(m->levels.size()) - 1);
    }));
}

std::int32_t __meshopt_mesh_build_levels(double mesh, double count, double ratio, double error, double flags, const std::vector<double>& weights)
{
    return static_cast<std::int32_t>(careful([&] {
        Mesh* m = freeMeshOf(mesh);
        SimplifyOptions o;
        if (!m || !optionsOf(0, error, flags, weights, o) || !chainOk(*m, count, ratio))
            return gErrorCode;
        std::vector<Level> levels;
        Fail f;
        if (!buildLevels(*m, whole(count), ratio, o, levels, f))
            return bad(f);
        m->levels.resize(1);
        for (Level& l : levels)
            m->levels.push_back(std::move(l));
        return good(static_cast<int>(m->levels.size()) - 1);
    }));
}

std::int32_t __meshopt_mesh_build_levels_async(double mesh, double count, double ratio, double error, double flags, const std::vector<double>& weights, const GMFunction& callback)
{
    Mesh* m = freeMeshOf(mesh);
    SimplifyOptions o;
    if (!m || !optionsOf(0, error, flags, weights, o) || !chainOk(*m, count, ratio))
        return gErrorCode;
    m->levels.resize(1);
    const JobPtr j = std::make_shared<Job>();
    j->id = mesh;
    j->mesh = gMeshes[mesh].mesh;
    j->count = whole(count);
    j->ratio = ratio;
    j->options = o;
    j->callback = callback;
    gMeshes[mesh].job = j;
    good();
    submit(j);
    return Ok;
}

std::int32_t __meshopt_mesh_quantize(double mesh, double position_bits, double normal_bits, double texcoord_bits, double other_bits)
{
    return static_cast<std::int32_t>(careful([&] {
        Mesh* m = freeMeshOf(mesh);
        Fail f;
        if (!m)
            return gErrorCode;
        return quantize(*m, whole(position_bits), whole(normal_bits), whole(texcoord_bits), whole(other_bits), f) ? good() : bad(f);
    }));
}

double __meshopt_mesh_pack(double mesh)
{
    return careful([&] {
        const Mesh* m = meshOf(mesh);
        Mesh out;
        Fail f;
        if (!m)
            return static_cast<double>(gErrorCode);
        return pack(*m, out, f) ? keep(std::move(out)) : static_cast<double>(bad(f));
    });
}

std::vector<double> __meshopt_mesh_layout(double mesh)
{
    const Mesh* m = meshOf(mesh);
    std::vector<double> r;
    if (!m)
        return r;
    r.push_back(m->layout.stride);
    for (const Attribute& a : m->layout.attributes)
        for (const int v : {a.kind, a.type, a.offset})
            r.push_back(v);
    good();
    return r;
}

// =====================================================================================================================
// Results
// =====================================================================================================================

double __meshopt_hold_output(double mesh, double level, double output)
{
    return careful([&]() -> double {
        gHeld.clear();
        const Mesh* m = meshOf(mesh);
        const Level* l = m ? levelOf(*m, level) : nullptr;
        if (!l)
            return gErrorCode;
        const int kind = output >= 0 && output <= 5 ? whole(output) : -1;
        if (kind < 0)
            return bad(InvalidArgument, "the output must be a value of MeshoptOutput");
        const std::size_t stride = static_cast<std::size_t>(m->layout.stride);
        if (kind == 3)
        {
            gHeld = m->bytes;
            return held();
        }
        if (kind >= 4)
        {
            const std::size_t size = kind == 4 ? 2 : 4;
            if (kind == 4 && m->count > 65536)
                return bad(NotPossible, "the mesh has more than 65536 vertices: use MeshoptOutput.Indices32");
            gHeld.resize(l->indices.size() * size);
            for (std::size_t i = 0; i < l->indices.size(); i++)
                for (std::size_t k = 0; k < size; k++)
                    gHeld[i * size + k] = static_cast<unsigned char>(l->indices[i] >> (8 * k) & 255);
            return held();
        }
        std::vector<unsigned int> made;
        if (kind == 1)
            made = strip(*m, *l);
        else if (kind == 2)
            made = edges(*m, *l);
        const std::vector<unsigned int>& order = kind == 0 ? l->indices : made;
        gHeld.resize(order.size() * stride);
        for (std::size_t i = 0; i < order.size(); i++)
            std::memcpy(&gHeld[i * stride], &m->bytes[order[i] * stride], stride);
        return held();
    });
}

double __meshopt_hold_file(double mesh)
{
    return careful([&]() -> double {
        gHeld.clear();
        const Mesh* m = meshOf(mesh);
        Fail f;
        if (!m)
            return gErrorCode;
        if (!encode(*m, gHeld, f))
            return bad(f);
        return held();
    });
}

double __meshopt_mesh_load(GMBuffer buffer, double offset, double size)
{
    return careful([&]() -> double {
        Range r;
        Mesh m;
        Fail f;
        if (!rangeOf(buffer, offset, size, r, "mesh data"))
            return gErrorCode;
        webReading(r.p, r.n);
        return decode(r.p, r.n, m, f) ? keep(std::move(m)) : bad(f);
    });
}

double __meshopt_hold_encoded(GMBuffer buffer, double offset, double codec, double count, double size)
{
    return careful([&]() -> double {
        gHeld.clear();
        Range r;
        std::size_t n = 0;
        Fail f;
        if (codec != 0 && codec != 1 && codec != 2)
            return bad(InvalidArgument, "the codec must be a value of MeshoptCodec");
        if (!itemsOf(buffer, offset, count, size, r, n, "data"))
            return gErrorCode;
        webReading(r.p, r.n);
        if (!encodeRaw(whole(codec), r.p, n, static_cast<std::size_t>(whole(size)), gHeld, f))
            return bad(f);
        return held();
    });
}

double __meshopt_hold_decoded(GMBuffer buffer, double offset, double bytes, double codec, double count, double size, double filter)
{
    return careful([&]() -> double {
        gHeld.clear();
        Range r;
        Fail f;
        if (codec != 0 && codec != 1 && codec != 2)
            return bad(InvalidArgument, "the codec must be a value of MeshoptCodec");
        if (filter != 0 && filter != 1 && filter != 2 && filter != 3)
            return bad(InvalidArgument, "the filter must be a value of MeshoptFilter");
        if (!(count >= 0 && count <= 1e9) || !(size >= 1 && size <= 256))
            return bad(InvalidArgument, "impossible count or size of the data");
        if (!rangeOf(buffer, offset, bytes, r, "data"))
            return gErrorCode;
        webReading(r.p, r.n);
        if (!decodeRaw(whole(codec), whole(filter), r.p, r.n, static_cast<std::size_t>(count), static_cast<std::size_t>(size), gHeld, f))
        {
            gHeld.clear();
            return bad(f);
        }
        return held();
    });
}

std::int32_t __meshopt_held_read(GMBuffer destination, double offset)
{
    Range r;
    if (!rangeOf(destination, offset, static_cast<double>(gHeld.size()), r, "result"))
        return gErrorCode;
    if (!gHeld.empty())
        std::memcpy(r.p, gHeld.data(), gHeld.size());
    webWritten(r.p, r.n);
    if (gHeld.capacity() > (4u << 20)) // a little is kept for the next call: new memory is slow
        std::vector<unsigned char>().swap(gHeld);
    else
        gHeld.clear();
    return good();
}
