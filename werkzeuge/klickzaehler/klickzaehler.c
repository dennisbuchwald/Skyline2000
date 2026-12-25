// Skyline 2000: tells the game how many mouse clicks the hardware has seen and how many macOS has let through.
// Window helpers may hold a click back until the game has answered all their questions. Reads two counters, nothing else.
// Build: werkzeuge/klickzaehler/bauen.sh
#include "gdextension_interface.h"
#include <ApplicationServices/ApplicationServices.h>

static GDExtensionClassLibraryPtr library;
static GDExtensionInterfaceStringNameNewWithLatin1Chars new_name;
static GDExtensionInterfaceStringNewWithLatin1Chars new_string;
static GDExtensionInterfaceClassdbRegisterExtensionClass5 add_class;
static GDExtensionInterfaceClassdbRegisterExtensionClassMethod add_method;
static GDExtensionInterfaceClassdbUnregisterExtensionClass drop_class;
static GDExtensionVariantFromTypeConstructorFunc vector_to_variant;

static uint32_t count(CGEventSourceStateID s, CGEventType t) { return CGEventSourceCounterForEventType(s, t); }
static void read_counters(int32_t r[4]) { // presses and releases: hardware, then what programs get
	r[0] = (int32_t)count(kCGEventSourceStateHIDSystemState, kCGEventLeftMouseDown);
	r[1] = (int32_t)count(kCGEventSourceStateHIDSystemState, kCGEventLeftMouseUp);
	r[2] = (int32_t)count(kCGEventSourceStateCombinedSessionState, kCGEventLeftMouseDown);
	r[3] = (int32_t)count(kCGEventSourceStateCombinedSessionState, kCGEventLeftMouseUp);
}
static void call(void *u, GDExtensionClassInstancePtr i, const GDExtensionConstVariantPtr *a, GDExtensionInt n, GDExtensionVariantPtr r, GDExtensionCallError *e) {
	int32_t v[4]; read_counters(v); vector_to_variant(r, v);
}
static void ptrcall(void *u, GDExtensionClassInstancePtr i, const GDExtensionConstTypePtr *a, GDExtensionTypePtr r) { read_counters(r); }

static void start(void *u, GDExtensionInitializationLevel level) {
	if (level != GDEXTENSION_INITIALIZATION_SCENE) return;
	void *cls, *parent, *method, *empty, *hint;
	new_name(&cls, "Klickzaehler", 0); new_name(&parent, "Object", 0); new_name(&method, "read", 0); new_name(&empty, "", 0); new_string(&hint, "");
	GDExtensionClassCreationInfo5 info = {0}; info.is_abstract = 1; info.is_exposed = 1;
	add_class(library, &cls, &parent, &info);
	GDExtensionPropertyInfo back = {0}; back.type = GDEXTENSION_VARIANT_TYPE_VECTOR4I; back.name = &empty; back.class_name = &empty; back.hint_string = &hint; back.usage = 6;
	GDExtensionClassMethodInfo m = {0}; m.name = &method; m.call_func = call; m.ptrcall_func = ptrcall; m.method_flags = GDEXTENSION_METHOD_FLAG_NORMAL | GDEXTENSION_METHOD_FLAG_STATIC; m.has_return_value = 1; m.return_value_info = &back;
	add_method(library, &cls, &m);
}
static void stop(void *u, GDExtensionInitializationLevel level) {
	if (level != GDEXTENSION_INITIALIZATION_SCENE) return;
	void *cls; new_name(&cls, "Klickzaehler", 0); drop_class(library, &cls);
}
__attribute__((visibility("default"))) GDExtensionBool klickzaehler_start(GDExtensionInterfaceGetProcAddress get, GDExtensionClassLibraryPtr lib, GDExtensionInitialization *r) {
	library = lib;
	new_name = (void *)get("string_name_new_with_latin1_chars"); new_string = (void *)get("string_new_with_latin1_chars");
	add_class = (void *)get("classdb_register_extension_class5"); add_method = (void *)get("classdb_register_extension_class_method"); drop_class = (void *)get("classdb_unregister_extension_class");
	vector_to_variant = ((GDExtensionInterfaceGetVariantFromTypeConstructor)(void *)get("get_variant_from_type_constructor"))(GDEXTENSION_VARIANT_TYPE_VECTOR4I);
	r->minimum_initialization_level = GDEXTENSION_INITIALIZATION_SCENE; r->initialize = start; r->deinitialize = stop; return 1;
}
