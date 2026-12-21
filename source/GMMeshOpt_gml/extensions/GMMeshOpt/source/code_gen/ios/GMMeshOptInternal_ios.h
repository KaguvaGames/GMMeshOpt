// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMMeshOptInternal : NSObject
- (char*)__EXT_NATIVE__meshopt_get_version;
- (char*)__EXT_NATIVE__meshopt_library_version;
- (double)__EXT_NATIVE__meshopt_is_ready;
- (double)__EXT_NATIVE__meshopt_last_error_code;
- (char*)__EXT_NATIVE__meshopt_last_error;
- (double)__EXT_NATIVE__meshopt_get_mesh_count;
- (double)__EXT_NATIVE__meshopt_shutdown;
- (double)__EXT_NATIVE__meshopt_mesh_exists:(double)mesh;
- (double)__EXT_NATIVE__meshopt_mesh_destroy:(double)mesh;
- (double)__EXT_NATIVE__meshopt_mesh_copy:(double)mesh;
- (double)__EXT_NATIVE__meshopt_mesh_get_info:(double)mesh arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__meshopt_mesh_get_level:(double)mesh arg1:(double)level arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__meshopt_mesh_get_stats:(double)mesh arg1:(double)level arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__meshopt_mesh_level_count:(double)mesh;
- (double)__EXT_NATIVE__meshopt_mesh_remove_levels:(double)mesh arg1:(double)from_level;
- (double)__EXT_NATIVE____meshopt_mesh_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____meshopt_mesh_create_indexed:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____meshopt_mesh_optimize:(double)mesh arg1:(double)what arg2:(double)overdraw_threshold;
- (double)__EXT_NATIVE____meshopt_mesh_add_level:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____meshopt_mesh_build_levels:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____meshopt_mesh_build_levels_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____meshopt_mesh_quantize:(double)mesh arg1:(double)position_bits arg2:(double)normal_bits arg3:(double)texcoord_bits arg4:(double)other_bits;
- (double)__EXT_NATIVE____meshopt_mesh_pack:(double)mesh;
- (double)__EXT_NATIVE____meshopt_mesh_layout:(double)mesh arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____meshopt_hold_output:(double)mesh arg1:(double)level arg2:(double)output;
- (double)__EXT_NATIVE____meshopt_hold_file:(double)mesh;
- (double)__EXT_NATIVE____meshopt_hold_encoded:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____meshopt_hold_decoded:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____meshopt_held_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____meshopt_mesh_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__GMMeshOpt_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMMeshOpt_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

