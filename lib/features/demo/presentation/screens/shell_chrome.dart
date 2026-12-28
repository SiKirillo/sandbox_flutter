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

/// Gallery mockup buttons add press-ripple and the 1px press offset.
CustomButtonOptions get demoGalleryButtonOptions =>
    demoShellButtonOptions.copyWith(pressMotion: true);

TextStyle _shellMicroStyle() {
  // Mockup `.block-label` / `.micro` — Space Mono, 9px, wide tracking.
  return TextTypography.mono(
    fontSize: 9.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.2,
    color: PaletteColors.textGray(),
  );
}

/// Home mockup `.micro` is 10px / 0.12em. Other screens keep [_shellMicroStyle].
TextStyle _homeMicroStyle() {
  return TextTypography.mono(
    fontSize: 10.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.2,
    color: PaletteColors.textGray(),
  );
}

/// Home section heads use mockup `--soft`, while the eyebrow stays `--muted`.
TextStyle _homeSectionMicroStyle() {
  return _homeMicroStyle().copyWith(color: PaletteColors.textAlternative());
}

/// Account mockup `.micro` is 10px / 0.12em. Widgets keep [_shellMicroStyle].
TextStyle _accountMicroStyle() {
  return _homeMicroStyle();
}

/// Account section heads use mockup `--soft`.
TextStyle _accountSectionMicroStyle() {
  return _homeSectionMicroStyle();
}

TextStyle _shellCountStyle() {
  return TextTypography.mono(
    fontSize: 10.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.6,
    color: PaletteColors.textGray(),
  );
}

const _coverFilterIdle = <double>[
  0.90, 0, 0, 0, -10, //
  0, 0.90, 0, 0, -10, //
  0, 0, 0.90, 0, -10, //
  0, 0, 0, 1, 0,
];

const _coverFilterSelected = <double>[
  0.98, 0, 0, 0, -4, //
  0, 0.98, 0, 0, -4, //
  0, 0, 0.98, 0, -4, //
  0, 0, 0, 1, 0,
];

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
  final TextStyle? titleStyle;

  const DemoSectionHead({
    super.key,
    required this.title,
    this.count,
    this.margin = const EdgeInsets.only(top: 20.0, bottom: 8.0),
    this.titleStyle,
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
              style: titleStyle ?? _shellMicroStyle(),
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
  final bool homeRipple;

  const DemoSurfaceTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.homeRipple = false,
  });

  CustomListTileOptions get _options => CustomListTileOptions(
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
    showSplash: !homeRipple,
  );

  @override
  Widget build(BuildContext context) {
    final tile = CustomListTile(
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
      options: _options,
      onTap: onTap,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: homeRipple
          ? PressRippleHost(
              borderRadius: BorderRadius.circular(12.0),
              child: tile,
            )
          : tile,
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

int _coverCachePx(BuildContext context, double logical) {
  return (logical * MediaQuery.devicePixelRatioOf(context)).round();
}

/// Module card from the home library grid.
class DemoModuleCard extends StatefulWidget {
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
  State<DemoModuleCard> createState() => _DemoModuleCardState();
}

class _DemoModuleCardState extends State<DemoModuleCard>
    with TickerProviderStateMixin {
  late final AnimationController _selected;
  late final AnimationController _press;
  late final AnimationController _ripple;
  Offset? _rippleOrigin;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _selected = AnimationController(
      vsync: this,
      duration: OtherConstants.motionBase,
      value: widget.selected ? 1.0 : 0.0,
    );
    _press = AnimationController(
      vsync: this,
      duration: OtherConstants.motionFast,
    );
    _ripple =
        AnimationController(vsync: this, duration: OtherConstants.pressRipple)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && mounted) {
              setState(() => _rippleOrigin = null);
            }
          });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSelected(animate: false);
  }

  @override
  void didUpdateWidget(covariant DemoModuleCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _syncSelected(animate: true);
    }
  }

  void _syncSelected({required bool animate}) {
    final target = widget.selected ? 1.0 : 0.0;
    if (!animate || _reduceMotion) {
      _selected.value = target;
      return;
    }
    if (widget.selected) {
      _selected.forward();
    } else {
      _selected.reverse();
    }
  }

  @override
  void dispose() {
    _selected.dispose();
    _press.dispose();
    _ripple.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_reduceMotion) {
      return;
    }
    _press.forward();
    setState(() => _rippleOrigin = event.localPosition);
    _ripple.forward(from: 0.0);
  }

  void _onPointerEnd(PointerEvent event) {
    if (_reduceMotion) {
      return;
    }
    _press.reverse();
  }

  Widget _coverImage({
    required bool selectedLook,
    required int? cacheWidth,
    required int? cacheHeight,
  }) {
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(
        selectedLook ? _coverFilterSelected : _coverFilterIdle,
      ),
      child: Image.asset(
        _moduleCoverAsset(widget.art),
        fit: BoxFit.cover,
        alignment: Alignment.center,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(8.0);
    final dprHeight = widget.wide ? 82.0 : 66.0;
    final cacheHeight = _coverCachePx(context, dprHeight);
    final cacheWidth = widget.wide ? _coverCachePx(context, 96.0) : null;

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.title,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_selected, _press, _ripple]),
            builder: (context, _) {
              final t = OtherConstants.easeStandard.transform(_selected.value);
              final pressT = OtherConstants.easeStandard.transform(
                _press.value,
              );
              final surface = Color.lerp(
                PaletteColors.elevatedSurface(),
                PaletteColors.moduleSelected(),
                t,
              )!;
              final coverColor = Color.lerp(
                PaletteColors.moduleCover(),
                PaletteColors.moduleCoverActive(),
                t,
              )!;
              final chipColor = Color.lerp(
                PaletteColors.meta(),
                PaletteColors.accentSoft(),
                t,
              )!;
              final borderColor = Color.lerp(
                PaletteColors.buttonBorder(),
                PaletteColors.moduleSelectedBorder(),
                t,
              )!;

              final cover = Container(
                height: widget.wide ? double.infinity : 66.0,
                width: widget.wide ? 96.0 : null,
                decoration: BoxDecoration(
                  color: coverColor,
                  border: Border(
                    bottom: widget.wide
                        ? BorderSide.none
                        : BorderSide(color: PaletteColors.text125()),
                    right: widget.wide
                        ? BorderSide(color: PaletteColors.text125())
                        : BorderSide.none,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _coverImage(
                      selectedLook: false,
                      cacheWidth: cacheWidth,
                      cacheHeight: cacheHeight,
                    ),
                    Opacity(
                      opacity: t,
                      child: _coverImage(
                        selectedLook: true,
                        cacheWidth: cacheWidth,
                        cacheHeight: cacheHeight,
                      ),
                    ),
                    Positioned(
                      bottom: 7.0,
                      right: 9.0,
                      child: _coverChip(widget.code, color: chipColor),
                    ),
                    Positioned(
                      top: 7.0,
                      right: 9.0,
                      child: Opacity(
                        opacity: t,
                        child: _coverChip(
                          'demo.home.module_open'.tr(),
                          color: PaletteColors.accentSoft(),
                        ),
                      ),
                    ),
                  ],
                ),
              );

              final copy = Padding(
                padding: EdgeInsets.fromLTRB(
                  widget.wide ? 12.0 : 10.0,
                  widget.wide ? 11.0 : 8.0,
                  widget.wide ? 12.0 : 10.0,
                  widget.wide ? 11.0 : 9.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: widget.wide
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    CustomText(
                      text: widget.title,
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
                      text: widget.hint,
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

              final body = widget.wide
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

              return Transform.translate(
                offset: Offset(0.0, pressT),
                child: ClipRRect(
                  borderRadius: radius,
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    color: surface,
                    child: Listener(
                      onPointerDown: _onPointerDown,
                      onPointerUp: _onPointerEnd,
                      onPointerCancel: _onPointerEnd,
                      child: Stack(
                        fit: StackFit.passthrough,
                        children: [
                          body,
                          Positioned.fill(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: radius,
                                  border: Border.all(color: borderColor),
                                  boxShadow: t == 0.0
                                      ? null
                                      : [
                                          BoxShadow(
                                            color: PaletteColors.moduleSelectedOuter()
                                                .withValues(
                                                  alpha:
                                                      PaletteColors.moduleSelectedOuter()
                                                          .a *
                                                      t,
                                                ),
                                            spreadRadius: 1.0,
                                          ),
                                        ],
                                ),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Opacity(
                                opacity: t,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: radius,
                                    border: Border.all(
                                      color:
                                          PaletteColors.moduleSelectedInner(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_rippleOrigin != null)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: PressRipplePainter(
                                    origin: _rippleOrigin!,
                                    progress: OtherConstants.pressRippleCurve
                                        .transform(_ripple.value),
                                    color: PaletteColors.text().withValues(
                                      alpha: 0.28,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Positioned.fill(
                            child: Material(
                              type: MaterialType.transparency,
                              child: InkWell(
                                onTap: widget.onTap,
                                splashFactory: NoSplash.splashFactory,
                                splashColor: PaletteColors.transparent(),
                                highlightColor: PaletteColors.transparent(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Midnight theme card from the gallery board.
///
/// The Ember disc and switch stop are drawn so the later theme can reuse this
/// control. A tap keeps Midnight; [PaletteColors] does not switch.
class DemoThemeCard extends StatefulWidget {
  final VoidCallback? onTap;

  const DemoThemeCard({super.key, this.onTap});

  @override
  State<DemoThemeCard> createState() => _DemoThemeCardState();
}

class _DemoThemeCardState extends State<DemoThemeCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      label: 'demo.gallery.theme_midnight'.tr(),
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? 0.995 : 1.0,
        duration: reduceMotion ? Duration.zero : OtherConstants.motionFast,
        curve: OtherConstants.easeStandard,
        child: Material(
          color: PaletteColors.elevatedSurface(),
          borderRadius: BorderRadius.circular(14.0),
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: _setPressed,
            splashFactory: NoSplash.splashFactory,
            splashColor: PaletteColors.transparent(),
            highlightColor: PaletteColors.transparent(),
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
      ),
    );
  }
}

/// Preferences block with the Account language card.
class DemoLanguagePreferences extends StatelessWidget {
  const DemoLanguagePreferences({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locator<LocaleProvider>(),
      builder: (context, _) {
        final language = locator<LocaleProvider>().language;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DemoSectionHead(
              title: 'demo.account.preferences'.tr(),
              count: language == LanguageType.ru ? 'RU' : 'EN',
              margin: const EdgeInsets.only(top: 22.0, bottom: 8.0),
              titleStyle: _accountSectionMicroStyle(),
            ),
            const DemoLanguageCard(),
          ],
        );
      },
    );
  }
}

/// Mockup `.lang-card` with an EN/RU segmented control.
class DemoLanguageCard extends StatefulWidget {
  const DemoLanguageCard({super.key});

  @override
  State<DemoLanguageCard> createState() => _DemoLanguageCardState();
}

class _DemoLanguageCardState extends State<DemoLanguageCard>
    with SingleTickerProviderStateMixin {
  static LanguageType? _thumbLanguage;

  late final AnimationController _thumb;

  LanguageType get _language => locator<LocaleProvider>().language;

  @override
  void initState() {
    super.initState();
    final start = _thumbLanguage ?? _language;
    _thumbLanguage = _language;
    _thumb = AnimationController(
      vsync: this,
      duration: OtherConstants.motionBase,
      value: start == LanguageType.ru ? 1.0 : 0.0,
    );
    locator<LocaleProvider>().addListener(_syncThumb);
    if (start != _language) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncThumb());
    }
  }

  @override
  void dispose() {
    locator<LocaleProvider>().removeListener(_syncThumb);
    _thumb.dispose();
    super.dispose();
  }

  void _syncThumb() {
    if (!mounted) {
      return;
    }
    final target = _language == LanguageType.ru ? 1.0 : 0.0;
    _thumbLanguage = _language;
    if (MediaQuery.disableAnimationsOf(context)) {
      _thumb.value = target;
      return;
    }
    _thumb.animateTo(target, curve: OtherConstants.easeStandard);
  }

  Future<void> _select(LanguageType language) async {
    if (_language == language) {
      return;
    }
    await locator<LocaleProvider>().updateLocale(
      context: context,
      language: language,
    );
    if (!mounted) {
      return;
    }
    locator<InAppToastProvider>().addToast(
      InAppToastData.custom(
        key: const ValueKey('app-toast'),
        description: language == LanguageType.ru
            ? 'demo.account.language_toast_ru'.tr()
            : 'demo.account.language_toast_en'.tr(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = _language;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PaletteColors.elevatedSurface(),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: PaletteColors.buttonBorderAlternative()),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomText(
              text: 'demo.account.language'.tr(),
              style: TextTypography.semiBold14().copyWith(
                color: PaletteColors.text(),
                height: 1.25,
              ),
              maxLines: 1,
              isVerticalCentered: false,
            ),
            SizedBox(height: 2.0),
            CustomText(
              text: 'demo.account.language_hint'.tr(),
              style: TextTypography.regular12().copyWith(
                color: PaletteColors.textGray(),
                height: 1.35,
              ),
              maxLines: 2,
              isVerticalCentered: false,
            ),
            SizedBox(height: 10.0),
            DecoratedBox(
              decoration: BoxDecoration(
                color: PaletteColors.navBar(),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: PaletteColors.buttonBorder()),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final thumbWidth = constraints.maxWidth / 2;
                    return SizedBox(
                      height: 48.0,
                      child: Stack(
                        children: [
                          AnimatedBuilder(
                            animation: _thumb,
                            builder: (context, _) {
                              return Positioned(
                                left: thumbWidth * _thumb.value,
                                top: 0.0,
                                bottom: 0.0,
                                width: thumbWidth,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: PaletteColors.navBarItemActive(),
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                ),
                              );
                            },
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: _DemoLanguageOption(
                                  label: 'demo.account.language_en'.tr(),
                                  selected: language == LanguageType.en,
                                  onTap: () => _select(LanguageType.en),
                                ),
                              ),
                              Expanded(
                                child: _DemoLanguageOption(
                                  label: 'demo.account.language_ru'.tr(),
                                  selected: language == LanguageType.ru,
                                  onTap: () => _select(LanguageType.ru),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoLanguageOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DemoLanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 48.0,
          child: Center(
            child: CustomText(
              text: label,
              style: TextTypography.semiBold14().copyWith(
                height: 1.0,
                color: selected
                    ? PaletteColors.textWhite()
                    : PaletteColors.textGray(),
              ),
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}
