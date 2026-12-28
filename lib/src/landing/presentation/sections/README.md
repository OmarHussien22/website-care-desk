# How to Add a New Landing Section

Follow these five steps every time you add a section. Do not deviate — this keeps the architecture consistent across phases.

---

## 1. Create the section folder

```
sections/
  <name>/
    <name>_section.dart     ← main section widget
    widgets/                ← section-local widgets only (not shared)
```

Real examples: `sections/marketing/product_section.dart` and
`sections/journey/journey_section.dart`.

---

## 2. Write the section widget

Wrap the content in `AnchoredSection`. It registers the section with
`LandingScrollController`, so the menu can scroll to it and highlight it.

```dart
class ReportsSection extends StatelessWidget {
  const ReportsSection({super.key});

  @override
  Widget build(BuildContext context) => const AnchoredSection(
    sectionId: 'reports', // unique string id
    background: LandingColors.surfaceElevated,
    child: Text('...'),
  );
}
```

A section with its own full-width layout uses `SectionRegion` instead, which
only registers the anchor (see the journey section).

Product pictures go through `ScreenShot` / `PhoneFrame`. They pick the Arabic
or English file from `assets/images/screens/<name>_<ar|en>.webp`.

**Rules enforced by `SectionWrapper`:**
- Vertical padding is `AppSpacing.section` (override via `verticalPaddingOverride`).
- Content is capped at 1440px on desktop+.
- Mobile/tablet get horizontal padding from `AppSpacing.md`.

---

## 3. Alternate backgrounds

Sections alternate between `surfaceElevated` (white / dark card) and `surfaceMuted` (off-white / dark muted). By convention, odd-indexed sections use `surfaceMuted`:

```dart
background: sectionIndex.isOdd
    ? LandingColors.surfaceMuted
    : LandingColors.surfaceElevated,
```

---

## 4. Register in `LandingPage`

Add the section, in order, to the `sections` list in
`lib/src/landing/presentation/pages/landing_page.dart`.

---

## 5. (Optional) Add a navbar link

If the section should appear in the navbar, add an entry to `landingNavLinks` pointing to the section's `sectionId`. The navbar calls `LandingScrollController.scrollTo(id)` to animate there.

---

## Token cheat-sheet

| Need | Token |
|------|-------|
| Vertical section padding | `AppSpacing.section.resolve(context)` |
| Inner content gap | `AppSpacing.lg.resolve(context)` |
| Card-level gap | `AppSpacing.md.resolve(context)` |
| Typography | `AppTextStyles.of(context, TextRole.displayXL)` |
| Colors | `LandingColors.textPrimary`, `.surfaceMuted`, `.accentGradient`, … |
| Breakpoint check | `context.screenSize`, `ScreenSizeX.of(context)` |
| Staggered entrance | `StaggeredChildren(children: [...])` |
| Hover effect (web) | `HoverScale(child: ...)` |
