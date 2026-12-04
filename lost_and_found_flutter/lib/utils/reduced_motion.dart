import 'reduced_motion_stub.dart'
    if (dart.library.js_interop) 'reduced_motion_web.dart'
    as platform;

/// Whether the person asked their device for less motion. On the web this
/// reads the browser's `prefers-reduced-motion`, which Flutter's own
/// `disableAnimations` doesn't reflect there.
bool prefersReducedMotion() => platform.prefersReducedMotion();
