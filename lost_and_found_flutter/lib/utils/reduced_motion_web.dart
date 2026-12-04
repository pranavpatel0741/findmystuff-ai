import 'package:web/web.dart' as web;

bool prefersReducedMotion() =>
    web.window.matchMedia('(prefers-reduced-motion: reduce)').matches;
