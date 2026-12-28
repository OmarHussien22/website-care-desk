import 'package:coursaty/src/landing/presentation/widgets/molecules/screen_shot.dart';
import 'package:coursaty/src/landing/core/breakpoints/screen_size.dart';
import 'package:coursaty/src/landing/core/theme/landing_colors.dart';
import 'package:coursaty/src/landing/core/typography/text_role.dart';
import 'package:coursaty/src/landing/presentation/widgets/layout/anchored_section.dart';
import 'package:coursaty/src/shared/presentation/widgets/general_widgets/text/custom_text_lib.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

const _tools = [
  (name: 'patients', key: 'product.patients'),
  (name: 'day', key: 'product.day'),
  (name: 'reports', key: 'product.reports'),
  (name: 'week', key: 'product.week'),
];

/// The rest of the clinic's work: pick a line, see its real screen.
class ProductSection extends StatefulWidget {
  const ProductSection({super.key});

  @override
  State<ProductSection> createState() => _ProductSectionState();
}

class _ProductSectionState extends State<ProductSection> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final wide = ScreenSizeX.of(context).isLaptopOrLarger;
    final still = MediaQuery.disableAnimationsOf(context);
    return AnchoredSection(
      sectionId: 'product',
      background: LandingColors.surfaceElevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Semantics(
              header: true,
              child: CustomText(
                'product.title'.tr,
                role: TextRole.displayLG,
                color: LandingColors.textPrimary,
              ),
            ),
          ),
          SizedBox(height: wide ? 56 : 28),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: _list(withShots: false)),
                const SizedBox(width: 56),
                Expanded(
                  flex: 9,
                  child: AnimatedSwitcher(
                    duration: still
                        ? Duration.zero
                        : const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    child: _Shot(
                      key: ValueKey(_selected),
                      tool: _tools[_selected],
                    ),
                  ),
                ),
              ],
            )
          else
            _list(withShots: true),
        ],
      ),
    );
  }

  Widget _list({required bool withShots}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, tool) in _tools.indexed) ...[
        Divider(color: LandingColors.borderSubtle, height: 1),
        _ToolRow(
          titleKey: '${tool.key}.title',
          descKey: '${tool.key}.desc',
          selected: index == _selected,
          onTap: () => setState(() => _selected = index),
        ),
        if (withShots && index == _selected)
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: _Shot(tool: tool),
          ),
      ],
      Divider(color: LandingColors.borderSubtle, height: 1),
    ],
  );
}

class _Shot extends StatelessWidget {
  const _Shot({super.key, required this.tool});

  final ({String name, String key}) tool;

  @override
  Widget build(BuildContext context) {
    final shot = ScreenShot.content(tool.name, labelKey: '${tool.key}.title');
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LandingColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: LandingColors.accent.withValues(alpha: 0.14),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: ScreenSizeX.of(context).isMobile
            // Zoomed on the start of the page, so its text can be read.
            ? AspectRatio(
                aspectRatio: 1,
                child: LayoutBuilder(
                  builder: (context, box) => OverflowBox(
                    alignment: AlignmentDirectional.topStart,
                    minWidth: box.maxWidth * 1.9,
                    maxWidth: box.maxWidth * 1.9,
                    maxHeight: double.infinity,
                    child: shot,
                  ),
                ),
              )
            : shot,
      ),
    );
  }
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({
    required this.titleKey,
    required this.descKey,
    required this.selected,
    required this.onTap,
  });

  final String titleKey;
  final String descKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: LandingColors.accent,
        alignment: AlignmentDirectional.centerStart,
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomText(
            titleKey.tr,
            role: TextRole.headingMD,
            color: selected
                ? LandingColors.textPrimary
                : LandingColors.textSecondary,
          ),
          if (selected) ...[
            const SizedBox(height: 8),
            CustomText(
              descKey.tr,
              role: TextRole.bodyMD,
              color: LandingColors.textSecondary,
            ),
          ],
        ],
      ),
    ),
  );
}
