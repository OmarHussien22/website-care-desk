import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

class InlineVideo extends StatefulWidget {
  const InlineVideo({super.key, required this.path, required this.onEnded});

  final String path;
  final VoidCallback onEnded;

  @override
  State<InlineVideo> createState() => _InlineVideoState();
}

class _InlineVideoState extends State<InlineVideo> {
  web.HTMLVideoElement? _video;

  @override
  void dispose() {
    _video?.pause();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'video',
    onElementCreated: (element) {
      final video = element as web.HTMLVideoElement;
      _video = video;
      video
        ..src = widget.path
        ..controls = true
        ..autoplay = true
        ..playsInline = true;
      video.style
        ..width = '100%'
        ..height = '100%'
        ..backgroundColor = '#082231';
      video.addEventListener(
        'ended',
        (web.Event _) {
          if (mounted) widget.onEnded();
        }.toJS,
      );
    },
  );
}
