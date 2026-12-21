// Meshes with detail levels on top of meshoptimizer. Nothing of GameMaker in here.
#pragma once
#include <atomic>
#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace gmmeshopt
{

enum Error : int
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BufferTooSmall = -4,
    InvalidData = -5,
    DamagedData = -6,
    NotPossible = -7,
    Busy = -8
};

struct Fail
{
    int code = Ok;
    std::string message;
    bool set(int c, std::string m)
    {
        code = c;
        message = std::move(m);
        return false;
    }
};

enum Kind : int // what an attribute is
{
    Position = 0,
    Normal = 1,
    Colour = 2,
    Texcoord = 3,
    Other = 4
};
enum Type : int
{
    Float1 = 1,
    Float2 = 2,
    Float3 = 3,
    Float4 = 4,
    Bytes4 = 5
};
inline int typeSize(int t) { return t == Bytes4 ? 4 : t * 4; }

struct Attribute
{
    int kind = Other, type = Float1, offset = 0;
};
struct Layout
{
    int stride = 0;
    std::vector<Attribute> attributes;
    bool check(Fail& f) const;
    const Attribute* find(int kind) const;
};

struct Level
{
    std::vector<unsigned int> indices;
    float error = 0; // units of the model
};

// How a packed mesh gets its numbers back: value = packed / 65535 * scale + low
struct Packing
{
    bool on = false;
    float low[3] = {0, 0, 0}, scale = 0;
    float uvLow[2] = {0, 0}, uvScale[2] = {1, 1};
};

struct Mesh
{
    Layout layout;
    std::size_t count = 0;                       // different vertices
    std::vector<unsigned char> bytes;            // count * stride
    std::vector<float> positions;                // count * 3; a packed mesh has them too
    std::vector<Level> levels;                   // 0 = the full mesh
    std::size_t sourceVertices = 0, dropped = 0; // vertices that came in; triangles without a surface that were left out
    float low[3] = {0, 0, 0}, high[3] = {0, 0, 0};
    Packing packing;
};

struct Input
{
    const unsigned char* vertices = nullptr;
    std::size_t count = 0;
    const unsigned char* indices = nullptr; // nullptr = the vertices as they come
    std::size_t indexCount = 0;
    int indexSize = 4;
    bool strip = false;
};
bool create(const Input& in, const Layout& layout, Mesh& out, Fail& f);

enum Optimize : int
{
    OptimizeCache = 1,
    OptimizeOverdraw = 2,
    OptimizeFetch = 4
};
void optimize(Mesh& m, int what, float threshold);

enum Simplify : int
{
    LockBorder = 1,
    Prune = 2,
    Regular = 4,
    Permissive = 8,
    Sloppy = 16
};
struct SimplifyOptions
{
    double triangles = 0; // aim for so many
    double error = -1;    // at most, units of the model; -1 = no limit
    int flags = Prune;
    float normal = 0.5f, colour = 0.5f, texcoord = 0;
};
bool simplify(const Mesh& m, const std::vector<unsigned int>& from, const SimplifyOptions& o, Level& out, Fail& f);
// Up to `count` levels, each with `ratio` of the triangles of the one before. Stops where it gains little
bool buildLevels(const Mesh& m, int count, double ratio, const SimplifyOptions& o, std::vector<Level>& out, Fail& f, const std::atomic<bool>* stop = nullptr);

bool quantize(Mesh& m, int positionBits, int normalBits, int texcoordBits, int otherBits, Fail& f);
bool pack(const Mesh& m, Mesh& out, Fail& f);

struct Stats
{
    double triangles = 0, vertices = 0, stripVertices = 0;
    double transformsPerTriangle = 0, transformsPerVertex = 0, overdraw = 0, overfetch = 0;
};
Stats analyze(const Mesh& m, const Level& l);
std::size_t usedVertices(const Mesh& m, const Level& l);

std::vector<unsigned int> strip(const Mesh& m, const Level& l);
// Each edge of the triangles once, as pairs
std::vector<unsigned int> edges(const Mesh& m, const Level& l);

// The file format of the extension: all levels, compressed, with a checksum
bool encode(const Mesh& m, std::vector<unsigned char>& out, Fail& f);
bool decode(const unsigned char* p, std::size_t n, Mesh& out, Fail& f);

// meshoptimizer's own formats, as the glTF extension EXT_meshopt_compression uses them
enum Codec : int
{
    Vertices = 0,
    Triangles = 1,
    Indices = 2
};
enum Filter : int
{
    NoFilter = 0,
    Octahedral = 1,
    Quaternion = 2,
    Exponential = 3
};
bool encodeRaw(int codec, const unsigned char* p, std::size_t count, std::size_t size, std::vector<unsigned char>& out, Fail& f);
bool decodeRaw(int codec, int filter, const unsigned char* p, std::size_t n, std::size_t count, std::size_t size, std::vector<unsigned char>& out, Fail& f);

std::uint32_t crc32(const unsigned char* p, std::size_t n);

} // namespace gmmeshopt
