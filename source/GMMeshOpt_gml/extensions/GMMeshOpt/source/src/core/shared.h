// What mesh.cpp and codec.cpp share
#pragma once
#include "mesh.h"

namespace gmmeshopt
{

constexpr std::size_t kMost = std::size_t{1} << 27;      // corners of one mesh. Keeps every size away from what 32-bit programs can count
constexpr std::size_t kMostBytes = std::size_t{1} << 30; // of its vertices
constexpr std::size_t kMostLevels = 32;

void measure(Mesh& m); // low and high, from the positions
bool readPositions(Mesh& m, Fail& f);
void unpackPositions(Mesh& m); // of a packed mesh, from its vertices
unsigned int indexAt(const unsigned char* p, int size, std::size_t i);

} // namespace gmmeshopt
