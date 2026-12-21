// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMMeshOptInternal_ios.h"
#import "native/GMMeshOptInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMMeshOptInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMMeshOptInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__meshopt_get_version
{
    return __EXT_NATIVE__meshopt_get_version();
}
- (char*)__EXT_NATIVE__meshopt_library_version
{
    return __EXT_NATIVE__meshopt_library_version();
}
- (double)__EXT_NATIVE__meshopt_is_ready
{
    return __EXT_NATIVE__meshopt_is_ready();
}
- (double)__EXT_NATIVE__meshopt_last_error_code
{
    return __EXT_NATIVE__meshopt_last_error_code();
}
- (char*)__EXT_NATIVE__meshopt_last_error
{
    return __EXT_NATIVE__meshopt_last_error();
}
- (double)__EXT_NATIVE__meshopt_get_mesh_count
{
    return __EXT_NATIVE__meshopt_get_mesh_count();
}
- (double)__EXT_NATIVE__meshopt_shutdown
{
    return __EXT_NATIVE__meshopt_shutdown();
}
- (double)__EXT_NATIVE__meshopt_mesh_exists:(double)mesh
{
    return __EXT_NATIVE__meshopt_mesh_exists(mesh);
}
- (double)__EXT_NATIVE__meshopt_mesh_destroy:(double)mesh
{
    return __EXT_NATIVE__meshopt_mesh_destroy(mesh);
}
- (double)__EXT_NATIVE__meshopt_mesh_copy:(double)mesh
{
    return __EXT_NATIVE__meshopt_mesh_copy(mesh);
}
- (double)__EXT_NATIVE__meshopt_mesh_get_info:(double)mesh arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__meshopt_mesh_get_info(mesh, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__meshopt_mesh_get_level:(double)mesh arg1:(double)level arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__meshopt_mesh_get_level(mesh, level, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__meshopt_mesh_get_stats:(double)mesh arg1:(double)level arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__meshopt_mesh_get_stats(mesh, level, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__meshopt_mesh_level_count:(double)mesh
{
    return __EXT_NATIVE__meshopt_mesh_level_count(mesh);
}
- (double)__EXT_NATIVE__meshopt_mesh_remove_levels:(double)mesh arg1:(double)from_level
{
    return __EXT_NATIVE__meshopt_mesh_remove_levels(mesh, from_level);
}
- (double)__EXT_NATIVE____meshopt_mesh_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_mesh_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_mesh_create_indexed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_mesh_create_indexed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_mesh_optimize:(double)mesh arg1:(double)what arg2:(double)overdraw_threshold
{
    return __EXT_NATIVE____meshopt_mesh_optimize(mesh, what, overdraw_threshold);
}
- (double)__EXT_NATIVE____meshopt_mesh_add_level:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_mesh_add_level(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_mesh_build_levels:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_mesh_build_levels(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_mesh_build_levels_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_mesh_build_levels_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_mesh_quantize:(double)mesh arg1:(double)position_bits arg2:(double)normal_bits arg3:(double)texcoord_bits arg4:(double)other_bits
{
    return __EXT_NATIVE____meshopt_mesh_quantize(mesh, position_bits, normal_bits, texcoord_bits, other_bits);
}
- (double)__EXT_NATIVE____meshopt_mesh_pack:(double)mesh
{
    return __EXT_NATIVE____meshopt_mesh_pack(mesh);
}
- (double)__EXT_NATIVE____meshopt_mesh_layout:(double)mesh arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE____meshopt_mesh_layout(mesh, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_hold_output:(double)mesh arg1:(double)level arg2:(double)output
{
    return __EXT_NATIVE____meshopt_hold_output(mesh, level, output);
}
- (double)__EXT_NATIVE____meshopt_hold_file:(double)mesh
{
    return __EXT_NATIVE____meshopt_hold_file(mesh);
}
- (double)__EXT_NATIVE____meshopt_hold_encoded:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_hold_encoded(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_hold_decoded:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_hold_decoded(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_held_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_held_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____meshopt_mesh_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____meshopt_mesh_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMMeshOpt_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMMeshOpt_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMMeshOpt_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMMeshOpt_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

