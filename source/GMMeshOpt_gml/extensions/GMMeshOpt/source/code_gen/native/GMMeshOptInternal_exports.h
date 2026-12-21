// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMMeshOpt_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMMeshOpt_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__meshopt_get_version();
GMEXPORT char* __EXT_NATIVE__meshopt_library_version();
GMEXPORT double __EXT_NATIVE__meshopt_is_ready();
GMEXPORT double __EXT_NATIVE__meshopt_last_error_code();
GMEXPORT char* __EXT_NATIVE__meshopt_last_error();
GMEXPORT double __EXT_NATIVE__meshopt_get_mesh_count();
GMEXPORT double __EXT_NATIVE__meshopt_shutdown();
GMEXPORT double __EXT_NATIVE__meshopt_mesh_exists(double mesh);
GMEXPORT double __EXT_NATIVE__meshopt_mesh_destroy(double mesh);
GMEXPORT double __EXT_NATIVE__meshopt_mesh_copy(double mesh);
GMEXPORT double __EXT_NATIVE__meshopt_mesh_get_info(double mesh, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__meshopt_mesh_get_level(double mesh, double level, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__meshopt_mesh_get_stats(double mesh, double level, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__meshopt_mesh_level_count(double mesh);
GMEXPORT double __EXT_NATIVE__meshopt_mesh_remove_levels(double mesh, double from_level);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_create_indexed(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_optimize(double mesh, double what, double overdraw_threshold);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_add_level(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_build_levels(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_build_levels_async(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_quantize(double mesh, double position_bits, double normal_bits, double texcoord_bits, double other_bits);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_pack(double mesh);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_layout(double mesh, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_hold_output(double mesh, double level, double output);
GMEXPORT double __EXT_NATIVE____meshopt_hold_file(double mesh);
GMEXPORT double __EXT_NATIVE____meshopt_hold_encoded(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_hold_decoded(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_held_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____meshopt_mesh_load(char* __arg_buffer, double __arg_buffer_length);

