{{flutter_js}}
{{flutter_build_config}}

// Start without Flutter's own service worker (it no longer caches and would
// replace ours); offline support comes from offline_sw.js, see index.html.
_flutter.loader.load();
