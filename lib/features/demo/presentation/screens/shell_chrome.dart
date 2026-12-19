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

  const DemoStatusBadge({
    super.key,
    required this.label,
    this.showDot = true,
  });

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
        trailing: trailing ??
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

/// Line-art cover matching the Open Design module diagrams.
class _ModuleCoverPainter extends CustomPainter {
  final DemoModuleArt art;
  final Color color;

  const _ModuleCoverPainter({required this.art, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final faint = Paint()
      ..color = color.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    switch (art) {
      case DemoModuleArt.camera:
        canvas.drawLine(Offset(8, size.height * 0.8), Offset(size.width - 8, size.height * 0.8), faint);
        canvas.drawRect(Rect.fromLTWH(17, 17, 31, 34), paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(25, 25, 16, 18), Radius.circular(2)),
          paint,
        );
        final c = Offset(size.width * 0.72, size.height * 0.5);
        canvas.drawCircle(c, 19, paint);
        canvas.drawCircle(c, 8, paint);
        canvas.drawLine(Offset(c.dx, c.dy - 19), Offset(c.dx, c.dy - 12), paint);
        canvas.drawLine(Offset(c.dx, c.dy + 12), Offset(c.dx, c.dy + 19), paint);
        canvas.drawLine(Offset(c.dx - 19, c.dy), Offset(c.dx - 12, c.dy), paint);
        canvas.drawLine(Offset(c.dx + 12, c.dy), Offset(c.dx + 19, c.dy), paint);
      case DemoModuleArt.scanner:
        final barPaint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(18, 17), Offset(size.width - 18, 17), faint);
        canvas.drawLine(Offset(18, size.height - 17), Offset(size.width - 18, size.height - 17), faint);
        for (var i = 0; i < 14; i++) {
          final x = 28.0 + i * 8.0;
          final h = 14.0 + (i % 4) * 5.0;
          canvas.drawLine(
            Offset(x, size.height * 0.5 - h / 2),
            Offset(x, size.height * 0.5 + h / 2),
            barPaint,
          );
        }
      case DemoModuleArt.log:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(18, 14, 62, 40), Radius.circular(4)),
          paint,
        );
        canvas.drawLine(Offset(26, 24), Offset(34, 24), paint);
        canvas.drawLine(Offset(26, 32), Offset(45, 32), paint);
        canvas.drawLine(Offset(26, 40), Offset(38, 40), paint);
        final line = Paint()
          ..color = color.withValues(alpha: 0.55)
          ..strokeWidth = 1.25
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(96, 22), Offset(144, 22), line);
        canvas.drawLine(Offset(96, 30), Offset(127, 30), line);
        canvas.drawLine(Offset(96, 38), Offset(136, 38), line);
        canvas.drawLine(Offset(96, 46), Offset(118, 46), line);
      case DemoModuleArt.health:
        final path = Path()
          ..moveTo(18, size.height * 0.5)
          ..lineTo(45, size.height * 0.5)
          ..lineTo(52, size.height * 0.5 - 16)
          ..lineTo(62, size.height * 0.5 + 16)
          ..lineTo(70, size.height * 0.5)
          ..lineTo(92, size.height * 0.5);
        canvas.drawPath(path, paint);
        final path2 = Path()
          ..moveTo(104, size.height * 0.5)
          ..lineTo(118, size.height * 0.5)
          ..lineTo(126, size.height * 0.5 - 12)
          ..lineTo(135, size.height * 0.5 + 12)
          ..lineTo(142, size.height * 0.5)
          ..lineTo(155, size.height * 0.5);
        canvas.drawPath(
          path2,
          Paint()
            ..color = color.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.25
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
        canvas.drawCircle(
          Offset(size.width - 24, size.height * 0.5),
          2.5,
          Paint()..color = color,
        );
      case DemoModuleArt.widgets:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(18, 18, 34, 12), Radius.circular(3)),
          paint,
        );
        canvas.drawLine(Offset(57, 24), Offset(76, 24), faint);
        canvas.drawLine(Offset(57, 30), Offset(68, 30), faint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(18, 40, 24, 12), Radius.circular(3)),
          paint,
        );
        canvas.drawLine(Offset(47, 46), Offset(76, 46), faint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(18, 62, 9, 9), Radius.circular(2)),
          paint,
        );
        final check = Path()
          ..moveTo(20.5, 66.5)
          ..lineTo(22.5, 68.5)
          ..lineTo(26, 64.5);
        canvas.drawPath(check, paint);
        canvas.drawLine(Offset(34, 66), Offset(67, 66), faint);
    }
  }

  @override
  bool shouldRepaint(covariant _ModuleCoverPainter oldDelegate) {
    return oldDelegate.art != art || oldDelegate.color != color;
  }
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
    final coverInk = selected
        ? PaletteColors.accentSoft().withValues(alpha: 0.64)
        : PaletteColors.text().withValues(alpha: 0.17);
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
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ModuleCoverPainter(art: art, color: coverInk),
            ),
          ),
          Positioned(
            bottom: 7.0,
            right: 9.0,
            child: CustomText(
              text: code,
              // Mockup `.cover-code` — mono, always accent-soft.
              style: TextTypography.mono(
                fontSize: 9.0,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.8,
                color: PaletteColors.accentSoft(),
              ),
            ),
          ),
          if (selected)
            Positioned(
              top: 7.0,
              right: 9.0,
              child: CustomText(
                text: 'demo.home.module_open'.tr().toUpperCase(),
                style: TextTypography.mono(
                  fontSize: 9.0,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.8,
                  color: PaletteColors.accentSoft(),
                ),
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
        mainAxisAlignment:
            wide ? MainAxisAlignment.center : MainAxisAlignment.start,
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
            children: [
              cover,
              copy,
            ],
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
