import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/core/video/inline_video.dart';
import 'package:coursaty/src/landing/presentation/sections/marketing/marketing_sections.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The two MedDesk films. Nothing downloads until one is pressed, and only one
/// plays at a time.
class VideosSection extends StatefulWidget {
  const VideosSection({super.key});

  @override
  State<VideosSection> createState() => _VideosSectionState();
}

class _VideosSectionState extends State<VideosSection> {
  static const _videos = [
    (name: 'tour', length: '0:53'),
    (name: 'problems', length: '1:11'),
  ];

  String? _playing;

  @override
  Widget build(BuildContext context) {
    final size = ScreenSizeX.of(context);
    final wide = size.isLaptopOrLarger;
    final cardWidth = size.isMobile ? 252.0 : 284.0;
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('videos.title'),
        const SizedBox(height: 12),
        CustomText(
          'videos.subtitle'.tr,
          role: TextRole.bodyLG,
          color: LandingColors.textSecondary,
        ),
      ],
    );
    final cards = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, video) in _videos.indexed) ...[
          if (index > 0) SizedBox(width: wide ? 32 : 18),
          Padding(
            padding: EdgeInsets.only(top: wide && index == 1 ? 56 : 0),
            child: SizedBox(
              width: cardWidth,
              child: _VideoCard(
                name: video.name,
                length: video.length,
                playing: _playing == video.name,
                onPlay: () => setState(() => _playing = video.name),
                onEnded: () => setState(() => _playing = null),
              ),
            ),
          ),
        ],
      ],
    );
    return AnchoredSection(
      sectionId: 'videos',
      background: LandingColors.surfaceMuted,
      child: wide
          ? Row(
              children: [
                Expanded(child: intro),
                const SizedBox(width: 56),
                cards,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                intro,
                const SizedBox(height: 28),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: cards,
                ),
              ],
            ),
    );
  }
}

class _VideoCard extends StatefulWidget {
  const _VideoCard({
    required this.name,
    required this.length,
    required this.playing,
    required this.onPlay,
    required this.onEnded,
  });

  final String name;
  final String length;
  final bool playing;
  final VoidCallback onPlay;
  final VoidCallback onEnded;

  @override
  State<_VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<_VideoCard> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final title = 'videos.${widget.name}'.tr;
    final still = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: LandingColors.night.withValues(alpha: 0.24),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: widget.playing
                  ? InlineVideo(
                      path: 'videos/${widget.name}.mp4',
                      onEnded: widget.onEnded,
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/screens/video_${widget.name}.webp',
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                        // Low enough to leave the cover's words readable.
                        Align(
                          alignment: const Alignment(0, 0.92),
                          child: AnimatedScale(
                            scale: _active && !still ? 1.1 : 1,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: LandingColors.night.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                size: 42,
                                color: LandingColors.accent,
                              ),
                            ),
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: '${'videos.play'.tr}: $title',
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              key: Key('play_${widget.name}'),
                              onTap: widget.onPlay,
                              onHover: (on) => setState(() => _active = on),
                              onFocusChange: (on) =>
                                  setState(() => _active = on),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        CustomText(
          title,
          role: TextRole.headingSM,
          color: LandingColors.textPrimary,
        ),
        CustomText(
          widget.length,
          role: TextRole.bodyMD,
          color: LandingColors.textSecondary,
        ),
      ],
    );
  }
}
