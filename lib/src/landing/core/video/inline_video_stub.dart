import 'package:flutter/widgets.dart';

/// Outside a browser (tests) there is nothing to play.
class InlineVideo extends StatelessWidget {
  const InlineVideo({super.key, required this.path, required this.onEnded});

  final String path;
  final VoidCallback onEnded;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
