/// Plays a file that ships next to the site, with the browser's own controls.
library;

export 'inline_video_stub.dart'
    if (dart.library.js_interop) 'inline_video_web.dart';
