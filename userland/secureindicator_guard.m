#import <objc/runtime.h>
#include <unistd.h>

/*
 * On a virtual display with no secure-indicator slots registered, iOS 26's
 * CASecureIndicatorLayer throws CASecureIndicatorLayerInvalidName while
 * committing the first SpringBoard frame. Catch only that layer's private
 * render-copy method so the rest of the transaction can continue.
 */
typedef void *(*rw_copy_render_layer_fn)(id, SEL, void *, unsigned int, unsigned int *);

static rw_copy_render_layer_fn rw_original_copy_render_layer;

static void *
rw_guarded_copy_render_layer(id self, SEL selector, void *transaction,
	unsigned int layer_flags, unsigned int *commit_flags)
{
	@try {
		return rw_original_copy_render_layer(self, selector, transaction, layer_flags, commit_flags);
	} @catch (id exception) {
		(void)exception;
		static const char message[] =
			"redwood26: skipped unavailable secure-indicator render layer\n";
		(void)write(STDERR_FILENO, message, sizeof(message) - 1);
		return NULL;
	}
}

__attribute__((constructor))
static void
rw_install_secure_indicator_guard(void)
{
	Class cls = objc_getClass("CASecureIndicatorLayer");
	SEL selector = sel_registerName("_copyRenderLayer:layerFlags:commitFlags:");
	Method method = cls != Nil ? class_getInstanceMethod(cls, selector) : NULL;

	if (method == NULL) {
		static const char message[] =
			"redwood26: secure-indicator render method unavailable\n";
		(void)write(STDERR_FILENO, message, sizeof(message) - 1);
		return;
	}
	rw_original_copy_render_layer = (rw_copy_render_layer_fn)method_getImplementation(method);
	if (rw_original_copy_render_layer == rw_guarded_copy_render_layer) {
		return;
	}
	(void)method_setImplementation(method, (IMP)rw_guarded_copy_render_layer);
	{
		static const char message[] =
			"redwood26: secure-indicator exception guard installed\n";
		(void)write(STDERR_FILENO, message, sizeof(message) - 1);
	}
}
