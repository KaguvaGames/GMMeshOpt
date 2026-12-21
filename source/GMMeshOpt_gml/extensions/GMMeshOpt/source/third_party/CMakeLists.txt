cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: meshoptimizer 1.3, unmodified (VERSION.txt names the download and its checksum), MIT licence.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb the static
#    libraries they link. gmmeshopt_names.h gives its names a prefix, so another extension's copy can't clash.
#  - No fused multiply-add: results must be the same on every processor.
# =============================================================================

add_library(ext_third_party INTERFACE)

set(MO_ROOT "${CMAKE_CURRENT_LIST_DIR}")
file(GLOB MO_FILES "${MO_ROOT}/meshoptimizer/*.cpp")
add_library(tp_meshopt OBJECT ${MO_FILES})
set_target_properties(tp_meshopt PROPERTIES POSITION_INDEPENDENT_CODE ON CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON CXX_STANDARD 17)
target_compile_definitions(tp_meshopt PRIVATE $<$<NOT:$<CONFIG:Debug>>:NDEBUG>)
if(MSVC)
  target_compile_options(tp_meshopt PRIVATE /W0 /O2 /fp:precise "/FI${MO_ROOT}/gmmeshopt_names.h")
else()
  target_compile_options(tp_meshopt PRIVATE -w -O3 -ffp-contract=off "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=." -include "${MO_ROOT}/gmmeshopt_names.h")
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_meshopt>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${MO_ROOT}" "${MO_ROOT}/meshoptimizer")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
endif()
