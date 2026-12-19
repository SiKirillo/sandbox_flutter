part of '../../demo.dart';

/// Horizontal inset used by mockup `app-scroll` (16px).
EdgeInsets shellBodyPadding(BuildContext context, {double top = 18.0}) {
  final bottom =
      12.0 +
      SizeConstants.defaultNavigationBarSize +
      MediaQuery.viewPaddingOf(context).bottom;
  return EdgeInsets.fromLTRB(16.0, top, 16.0, bottom);
}

/// Mockup buttons are 48px tall (project default is 56).
CustomButtonOptions get demoShellButtonOptions => CustomButtonOptions(
  height: 48.0,
  padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
  borderRadius: const BorderRadius.all(Radius.circular(12.0)),
  textStyle: TextTypography.semiBold14().copyWith(height: 1.0),
);

TextStyle _shellMicroStyle() {
  // Mockup `.block-label` / `.micro` — Space Mono, 9px, wide tracking.
  return TextTypography.mono(
    fontSize: 9.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.2,
    color: PaletteColors.textGray(),
  );
}

TextStyle _shellCountStyle() {
  return TextTypography.mono(
    fontSize: 10.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.6,
    color: PaletteColors.textGray(),
  );
}

/// Brand lockup: FS badge + product name, optional trailing chip.
class DemoBrandTop extends StatelessWidget {
  final Widget? trailing;

  const DemoBrandTop({super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 26.0,
      child: Row(
        children: [
          Container(
            width: 24.0,
            height: 24.0,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: PaletteColors.buttonBorder()),
              borderRadius: BorderRadius.circular(6.0),
            ),
            child: CustomText(
              text: 'FS',
              style: TextTypography.semiBold12().copyWith(
                fontSize: 9.0,
                height: 1.0,
                color: PaletteColors.accentSoft(),
              ),
            ),
          ),
          SizedBox(width: 9.0),
          Expanded(
            child: CustomText(
              text: EnvironmentConstants.appName,
              style: TextTypography.semiBold14().copyWith(
                fontSize: 12.0,
                height: 1.2,
                color: PaletteColors.text(),
              ),
              maxLines: 1,
              isVerticalCentered: false,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Guest / signed-in pill from the mockup top bar.
class DemoStatusBadge extends StatelessWidget {
  final String label;
  final bool showDot;

  const DemoStatusBadge({super.key, required this.label, this.showDot = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 22.0),
      padding: EdgeInsets.symmetric(horizontal: 7.0),
      decoration: BoxDecoration(
        color: PaletteColors.text().withValues(alpha: 0.02),
        border: Border.all(color: PaletteColors.buttonBorder()),
        borderRadius: BorderRadius.circular(999.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 5.0,
              height: 5.0,
              decoration: BoxDecoration(
                color: PaletteColors.textOrange(),
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 5.0),
          ],
          CustomText(
            text: label.toUpperCase(),
            style: TextTypography.medium10().copyWith(
              fontSize: 9.0,
              height: 1.0,
              letterSpacing: 0.72,
              color: PaletteColors.textAlternative(),
            ),
          ),
        ],
      ),
    );
  }
}

class DemoSectionHead extends StatelessWidget {
  final String title;
  final String? count;
  final EdgeInsetsGeometry margin;

  const DemoSectionHead({
    super.key,
    required this.title,
    this.count,
    this.margin = const EdgeInsets.only(top: 20.0, bottom: 8.0),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Row(
        children: [
          Expanded(
            child: CustomText(
              text: title.toUpperCase(),
              style: _shellMicroStyle(),
              isVerticalCentered: false,
            ),
          ),
          if (count != null)
            CustomText(
              text: count!,
              style: _shellCountStyle(),
              isVerticalCentered: false,
            ),
        ],
      ),
    );
  }
}

class DemoBlockLabel extends StatelessWidget {
  final String text;

  const DemoBlockLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 7.0),
      child: CustomText(
        text: text.toUpperCase(),
        style: _shellMicroStyle(),
        isVerticalCentered: false,
      ),
    );
  }
}

/// Surface row matching mockup `.tile`.
class DemoSurfaceTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const DemoSurfaceTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: CustomListTile(
        title: title,
        subtitle: subtitle,
        trailing:
            trailing ??
            (onTap == null
                ? null
                : Icon(
                    Icons.chevron_right,
                    size: 18.0,
                    color: PaletteColors.textGray(),
                  )),
        options: CustomListTileOptions(
          padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
          borderRadius: BorderRadius.circular(12.0),
          backgroundColor: PaletteColors.elevatedSurface(),
          titleStyle: TextTypography.semiBold14().copyWith(
            color: PaletteColors.text(),
          ),
          subtitleStyle: TextTypography.regular12().copyWith(
            color: PaletteColors.textGray(),
          ),
          contentAlignment: CrossAxisAlignment.start,
          titleAndSubtitleAlignment: MainAxisAlignment.center,
        ),
        onTap: onTap,
      ),
    );
  }
}

enum DemoModuleArt { camera, scanner, log, health, widgets }

String _moduleCoverAsset(DemoModuleArt art) {
  return switch (art) {
    DemoModuleArt.camera => ImageConstants.coverCamera,
    DemoModuleArt.scanner => ImageConstants.coverScanner,
    DemoModuleArt.log => ImageConstants.coverLog,
    DemoModuleArt.health => ImageConstants.coverHealth,
    DemoModuleArt.widgets => ImageConstants.coverWidgets,
  };
}

Widget _coverChip(String text, {required Color color}) {
  return Container(
    padding: const EdgeInsets.fromLTRB(5.0, 2.0, 5.0, 2.0),
    decoration: BoxDecoration(
      color: PaletteColors.coverChip(),
      borderRadius: BorderRadius.circular(3.0),
    ),
    child: CustomText(
      text: text,
      style: TextTypography.mono(
        fontSize: 9.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.8,
        color: color,
      ),
    ),
  );
}

/// Module card from the home library grid.
class DemoModuleCard extends StatelessWidget {
  final String title;
  final String hint;
  final String code;
  final DemoModuleArt art;
  final bool selected;
  final bool wide;
  final VoidCallback onTap;

  const DemoModuleCard({
    super.key,
    required this.title,
    required this.hint,
    required this.code,
    required this.art,
    required this.onTap,
    this.selected = false,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? PaletteColors.navBarItemActive()
        : PaletteColors.buttonBorder();
    final coverColor = selected
        ? PaletteColors.moduleCoverActive()
        : PaletteColors.moduleCover();
    final surface = selected
        ? PaletteColors.moduleSelected()
        : PaletteColors.elevatedSurface();

    final cover = Container(
      height: wide ? double.infinity : 66.0,
      width: wide ? 96.0 : null,
      decoration: BoxDecoration(
        color: coverColor,
        border: Border(
          bottom: wide
              ? BorderSide.none
              : BorderSide(color: PaletteColors.text125()),
          right: wide
              ? BorderSide(color: PaletteColors.text125())
              : BorderSide.none,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColorFiltered(
            colorFilter: ColorFilter.matrix(
              selected
                  ? const <double>[
                      0.98,
                      0,
                      0,
                      0,
                      -4,
                      0,
                      0.98,
                      0,
                      0,
                      -4,
                      0,
                      0,
                      0.98,
                      0,
                      -4,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]
                  : const <double>[
                      0.90,
                      0,
                      0,
                      0,
                      -10,
                      0,
                      0.90,
                      0,
                      0,
                      -10,
                      0,
                      0,
                      0.90,
                      0,
                      -10,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ],
            ),
            child: Image.asset(
              _moduleCoverAsset(art),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          Positioned(
            bottom: 7.0,
            right: 9.0,
            child: _coverChip(
              code,
              color: selected
                  ? PaletteColors.accentSoft()
                  : PaletteColors.meta(),
            ),
          ),
          if (selected)
            Positioned(
              top: 7.0,
              right: 9.0,
              child: _coverChip(
                'demo.home.module_open'.tr().toUpperCase(),
                color: PaletteColors.accentSoft(),
              ),
            ),
        ],
      ),
    );

    final copy = Padding(
      padding: EdgeInsets.fromLTRB(
        wide ? 12.0 : 10.0,
        wide ? 11.0 : 8.0,
        wide ? 12.0 : 10.0,
        wide ? 11.0 : 9.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: wide
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            style: TextTypography.semiBold16().copyWith(
              fontSize: 15.0,
              height: 1.2,
              color: PaletteColors.text(),
            ),
            maxLines: 1,
            isVerticalCentered: false,
          ),
          SizedBox(height: 2.0),
          CustomText(
            text: hint,
            style: TextTypography.regular12().copyWith(
              height: 1.3,
              color: PaletteColors.textGray(),
            ),
            maxLines: 1,
            isVerticalCentered: false,
          ),
        ],
      ),
    );

    // Clip so cover art / border follow the 8 px radius; ripple sits above
    // the CustomPaint so it is visible on the cover.
    final radius = BorderRadius.circular(8.0);
    final body = wide
        ? SizedBox(
            height: 82.0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                cover,
                Expanded(child: copy),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [cover, copy],
          );

    return ClipRRect(
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: surface,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            body,
            // Border drawn above the cover so the stroke is not clipped away.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: borderColor,
                      width: selected ? 1.5 : 1.0,
                    ),
                  ),
                ),
              ),
            ),
            // Ripple above CustomPaint so splash is visible on the cover.
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  splashColor: PaletteColors.text().withValues(alpha: 0.14),
                  highlightColor: PaletteColors.text().withValues(alpha: 0.06),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Midnight theme card from the gallery board.
///
/// The Ember disc and switch stop are drawn so the later theme can reuse this
/// control. A tap keeps Midnight; [PaletteColors] does not switch.
class DemoThemeCard extends StatelessWidget {
  final VoidCallback? onTap;

  const DemoThemeCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'demo.gallery.theme_midnight'.tr(),
      child: Material(
        color: PaletteColors.elevatedSurface(),
        borderRadius: BorderRadius.circular(14.0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.0),
          child: Ink(
            height: 76.0,
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(
                color: PaletteColors.buttonBorderAlternative(),
              ),
              gradient: RadialGradient(
                center: const Alignment(-0.52, 0.0),
                radius: 0.9,
                colors: [
                  PaletteColors.themeMidnightGlow(),
                  PaletteColors.elevatedSurface().withValues(alpha: 0.0),
                ],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44.0,
                  height: 44.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        PaletteColors.themeMidnightStart(),
                        PaletteColors.themeMidnightEnd(),
                      ],
                    ),
                    border: Border.all(color: PaletteColors.buttonBorder()),
                  ),
                ),
                SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomText(
                        text: 'demo.gallery.theme_midnight'.tr(),
                        style: TextTypography.semiBold14().copyWith(
                          color: PaletteColors.text(),
                        ),
                        isVerticalCentered: false,
                      ),
                      SizedBox(height: 2.0),
                      CustomText(
                        text: 'demo.gallery.theme_midnight_hint'.tr(),
                        style: TextTypography.regular12().copyWith(
                          fontSize: 11.0,
                          height: 1.35,
                          color: PaletteColors.textGray(),
                        ),
                        maxLines: 1,
                        isVerticalCentered: false,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.0),
                Container(
                  width: 60.0,
                  height: 34.0,
                  padding: const EdgeInsets.all(3.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999.0),
                    gradient: LinearGradient(
                      colors: [
                        PaletteColors.themeMidnightStart(),
                        PaletteColors.themeMidnightEnd(),
                        EmberPaletteColors.themeStart,
                      ],
                      stops: const [0.0, 0.52, 1.0],
                    ),
                    border: Border.all(
                      color: PaletteColors.buttonBorderAlternative(),
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 28.0,
                      height: 28.0,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PaletteColors.text(),
                        shape: BoxShape.circle,
                      ),
                      child: SvgPicture.asset(
                        ImageConstants.themeMoon,
                        width: 16.0,
                        height: 16.0,
                        colorFilter: ColorFilter.mode(
                          PaletteColors.scaffold(),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
