part of '../../health.dart';

class HealthConnectScreen extends StatefulWidget {
  static const routePath = '/health-connect';

  const HealthConnectScreen({super.key});

  @override
  State<HealthConnectScreen> createState() => _HealthConnectScreenState();
}

class _HealthConnectScreenState extends State<HealthConnectScreen> {
  static const _buttonOptions = CustomButtonOptions(
    height: 48.0,
    padding: EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 0.0),
    borderRadius: BorderRadius.all(Radius.circular(12.0)),
  );

  bool _isBusy = false;
  bool _isLinked = false;
  String? _statusMessage;
  List<HealthActivityImportCandidate> _candidates = const [];
  final Set<String> _selectedIds = <String>{};

  HealthConnectService get _service => locator<HealthConnectService>();

  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    final linked = await _service.hasRequiredPermissions();
    if (!mounted) {
      return;
    }

    setState(() => _isLinked = linked);
    if (linked) {
      await _onRefreshCandidates(showToast: false);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_isBusy) {
      return;
    }

    setState(() {
      _isBusy = true;
      _statusMessage = null;
    });

    try {
      await action();
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  void _toast(String description) {
    locator<InAppToastProvider>().addToast(
      InAppToastData.custom(
        key: const ValueKey('app-toast'),
        description: description,
      ),
    );
  }

  Future<void> _onConnect() async {
    await _run(() async {
      final ready = await _service.ensureReady();
      if (!mounted) {
        return;
      }

      setState(() {
        _isLinked = ready.isReady;
        _statusMessage = ready.isReady ? null : ready.message;
      });

      if (ready.isReady) {
        await _loadCandidates(selectImportable: true);
      }
    });
  }

  Future<void> _onRefreshCandidates({bool showToast = true}) async {
    await _run(() async {
      final ready = await _service.ensureReady();
      if (!ready.isReady) {
        setState(() {
          _isLinked = false;
          _statusMessage = ready.message;
        });
        return;
      }

      setState(() => _isLinked = true);
      await _loadCandidates(selectImportable: false);
      if (showToast) {
        _toast('health.toast_refreshed'.tr());
      }
    });
  }

  Future<void> _loadCandidates({required bool selectImportable}) async {
    final candidates = await _service.withAlreadyImportedStatus(
      await _service.readImportCandidates(),
    );
    final visible = [
      for (final candidate in candidates)
        if (!candidate.alreadyImported) candidate,
    ];

    if (!mounted) {
      return;
    }

    setState(() {
      _candidates = visible;
      _selectedIds
        ..clear()
        ..addAll(
          selectImportable
              ? visible.where((item) => item.canImport).map((item) => item.id)
              : const <String>[],
        );
    });
  }

  void _notifyImportFailure(HealthImportResult result) {
    locator<InAppNotificationProvider>().addNotification(
      InAppNotificationData.warning(
        message: result.errorMessage ?? 'health.import_error'.tr(),
      ),
    );
  }

  Future<void> _onImportSelected() async {
    final chosen = [
      for (final candidate in _candidates)
        if (_selectedIds.contains(candidate.id) && candidate.canImport)
          candidate,
    ];
    if (chosen.isEmpty) {
      return;
    }

    await _run(() async {
      final result = await _service.importEligibleCandidates(chosen);
      if (!result.isSuccess) {
        _notifyImportFailure(result);
        setState(() => _statusMessage = result.errorMessage);
        return;
      }

      _toast(
        result.importedCount == 1
            ? 'health.toast_imported_one'.tr()
            : 'health.toast_imported'.tr(
                namedArgs: {'count': '${result.importedCount}'},
              ),
      );
      await _loadCandidates(selectImportable: false);
    });
  }

  Future<void> _onOpenHealthConnect() async {
    await _service.openHealthConnect();
    _toast('health.toast_open'.tr());
  }

  void _toggleCandidate(HealthActivityImportCandidate candidate) {
    if (_isBusy || !candidate.canImport) {
      return;
    }

    setState(() {
      if (!_selectedIds.add(candidate.id)) {
        _selectedIds.remove(candidate.id);
      }
    });
  }

  void _toggleAll() {
    final importable = [
      for (final candidate in _candidates)
        if (candidate.canImport) candidate.id,
    ];
    final allSelected =
        importable.isNotEmpty && importable.every(_selectedIds.contains);

    setState(() {
      _selectedIds
        ..clear()
        ..addAll(allSelected ? const <String>[] : importable);
    });
  }

  void _onTab(int index) {
    const routes = ['/home', '/widgets', '/account'];
    AppNavigation.go(routes[index]);
  }

  int get _selectedCount => _candidates
      .where((item) => _selectedIds.contains(item.id) && item.canImport)
      .length;

  String get _importLabel {
    final count = _selectedCount;
    if (count == 0) {
      return 'health.import_selected'.tr();
    }
    if (count == 1) {
      return 'health.import_one'.tr();
    }
    return 'health.import_count'.tr(namedArgs: {'count': '$count'});
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      navigationBar: CustomNavigationBar(
        currentIndex: 0,
        onSelect: _onTab,
        items: [
          NavigationBarData(
            label: 'demo.nav.home'.tr(),
            icon: ImageConstants.tabHome,
          ),
          NavigationBarData(
            label: 'demo.nav.widgets'.tr(),
            icon: ImageConstants.tabWidgets,
          ),
          NavigationBarData(
            label: 'demo.nav.account'.tr(),
            icon: ImageConstants.tabAccount,
          ),
        ],
      ),
      options: ScaffoldWrapperOptions(
        safeArea: const [SafeAreaType.top],
        backgroundColor: PaletteColors.scaffold(),
      ),
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          return Column(
            children: [
              _HealthTopBar(onBack: AppNavigation.pop),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 16.0),
                  children: [
                    CustomText(
                      text: 'health.lead'.tr(),
                      style: TextTypography.regular16().copyWith(
                        height: 1.45,
                        color: PaletteColors.textAlternative(),
                      ),
                      maxLines: 3,
                      isVerticalCentered: false,
                    ),
                    const SizedBox(height: 20.0),
                    _HealthLinkCard(
                      isLinked: _isLinked,
                      autoImportEnabled: _service.isAutoImportEnabled,
                      isBusy: _isBusy,
                      onConnect: () => unawaited(_onConnect()),
                      onAutoImport: (value) {
                        if (_isBusy) {
                          return;
                        }
                        unawaited(_service.setAutoImportEnabled(value));
                      },
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 12.0),
                      CustomText(
                        text: _statusMessage!,
                        style: TextTypography.regular12().copyWith(
                          color: PaletteColors.textGray(),
                        ),
                        maxLines: 4,
                        isVerticalCentered: false,
                      ),
                    ],
                    const SizedBox(height: 16.0),
                    CustomButton(
                      content: _importLabel,
                      onTap: () => unawaited(_onImportSelected()),
                      isDisabled: _isBusy || _selectedCount == 0,
                      options: _buttonOptions.copyWith(
                        textStyle: TextTypography.semiBold14().copyWith(
                          height: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            content: 'health.open_app'.tr(),
                            type: CustomButtonType.bordered,
                            onTap: () => unawaited(_onOpenHealthConnect()),
                            isDisabled: _isBusy,
                            options: _buttonOptions.copyWith(
                              padding: const EdgeInsets.fromLTRB(
                                10.0,
                                0.0,
                                10.0,
                                0.0,
                              ),
                              textStyle: TextTypography.semiBold13().copyWith(
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8.0),
                        Expanded(
                          child: CustomButton(
                            content: 'health.refresh_candidates'.tr(),
                            type: CustomButtonType.bordered,
                            onTap: () => unawaited(_onRefreshCandidates()),
                            isDisabled: _isBusy,
                            options: _buttonOptions.copyWith(
                              padding: const EdgeInsets.fromLTRB(
                                10.0,
                                0.0,
                                10.0,
                                0.0,
                              ),
                              textStyle: TextTypography.semiBold13().copyWith(
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_isBusy) ...[
                      const SizedBox(height: 12.0),
                      Center(
                        child: CustomProgressIndicator.simple(
                          color: PaletteColors.navBarItemActive(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22.0),
                    Row(
                      children: [
                        Expanded(
                          child: CustomText(
                            text: 'health.candidates'.tr().toUpperCase(),
                            style: TextTypography.mono(
                              fontSize: 10.0,
                              letterSpacing: 1.2,
                              color: PaletteColors.textSoft(),
                            ),
                          ),
                        ),
                        CustomText(
                          text: _candidates.length.toString().padLeft(2, '0'),
                          style: TextTypography.mono(
                            fontSize: 10.0,
                            letterSpacing: 0.6,
                            color: PaletteColors.textGray(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    if (_candidates.isEmpty)
                      const _HealthEmptyState()
                    else ...[
                      for (final candidate in _candidates) ...[
                        _HealthCandidateTile(
                          candidate: candidate,
                          selected: _selectedIds.contains(candidate.id),
                          onTap: () => _toggleCandidate(candidate),
                        ),
                        const SizedBox(height: 8.0),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: CustomText(
                              text: 'health.selected_count'.tr(
                                namedArgs: {
                                  'selected': '$_selectedCount',
                                  'total': '${_candidates.length}',
                                },
                              ),
                              style: TextTypography.regular12().copyWith(
                                color: PaletteColors.textGray(),
                              ),
                            ),
                          ),
                          CustomButton.text(
                            content:
                                _candidates
                                        .where((item) => item.canImport)
                                        .isNotEmpty &&
                                    _candidates
                                        .where((item) => item.canImport)
                                        .every(
                                          (item) =>
                                              _selectedIds.contains(item.id),
                                        )
                                ? 'health.clear'.tr()
                                : 'health.select_all'.tr(),
                            onTap: _toggleAll,
                            isDisabled: _isBusy,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HealthTopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _HealthTopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: PaletteColors.buttonBorderAlternative()),
        ),
      ),
      child: SizedBox(
        height: 48.0,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              GestureDetector(
                onTap: onBack,
                behavior: HitTestBehavior.opaque,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 48.0,
                    minWidth: 48.0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        ImageConstants.cameraBack,
                        width: 18.0,
                        height: 18.0,
                        colorFilter: ColorFilter.mode(
                          PaletteColors.textSoft(),
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 5.0),
                      CustomText(
                        text: 'health.library'.tr(),
                        style: TextTypography.medium14().copyWith(
                          color: PaletteColors.textSoft(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4.0),
              Expanded(
                child: CustomText(
                  text: 'health.title'.tr().toUpperCase(),
                  style: TextTypography.mono(
                    fontSize: 10.0,
                    letterSpacing: 1.2,
                    color: PaletteColors.textGray(),
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HealthLinkCard extends StatelessWidget {
  final bool isLinked;
  final bool autoImportEnabled;
  final bool isBusy;
  final VoidCallback onConnect;
  final ValueChanged<bool> onAutoImport;

  const _HealthLinkCard({
    required this.isLinked,
    required this.autoImportEnabled,
    required this.isBusy,
    required this.onConnect,
    required this.onAutoImport,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLinked || isBusy ? null : onConnect,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: PaletteColors.elevatedSurface(),
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: PaletteColors.buttonBorderAlternative()),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 44.0,
                    height: 44.0,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: PaletteColors.navBarItemActive().withValues(
                        alpha: 0.12,
                      ),
                      borderRadius: BorderRadius.circular(13.0),
                    ),
                    child: SvgPicture.asset(
                      ImageConstants.healthMark,
                      width: 22.0,
                      height: 22.0,
                      colorFilter: ColorFilter.mode(
                        PaletteColors.accentSoft(),
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: 'health.title'.tr(),
                          style: TextTypography.semiBold14().copyWith(
                            color: PaletteColors.text(),
                          ),
                          isVerticalCentered: false,
                        ),
                        CustomText(
                          text: isLinked
                              ? 'health.linked_hint'.tr()
                              : 'health.unlinked_hint'.tr(),
                          style: TextTypography.regular12().copyWith(
                            color: PaletteColors.textGray(),
                          ),
                          maxLines: 2,
                          isVerticalCentered: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  _HealthPill(isLinked: isLinked),
                ],
              ),
              const SizedBox(height: 12.0),
              CustomDivider(color: PaletteColors.buttonBorderAlternative()),
              const SizedBox(height: 12.0),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: 'health.auto_import'.tr(),
                          style: TextTypography.semiBold14().copyWith(
                            color: PaletteColors.text(),
                          ),
                          isVerticalCentered: false,
                        ),
                        CustomText(
                          text: autoImportEnabled
                              ? 'health.auto_on'.tr()
                              : 'health.auto_off'.tr(),
                          style: TextTypography.regular12().copyWith(
                            color: PaletteColors.textGray(),
                          ),
                          isVerticalCentered: false,
                        ),
                      ],
                    ),
                  ),
                  CustomSwitch(
                    value: autoImportEnabled,
                    size: const Size(52.0, 32.0),
                    onChanged: onAutoImport,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HealthPill extends StatelessWidget {
  final bool isLinked;

  const _HealthPill({required this.isLinked});

  @override
  Widget build(BuildContext context) {
    final color = isLinked
        ? PaletteColors.successInk()
        : PaletteColors.textSoft();

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(48.0),
        border: Border.all(
          color: isLinked
              ? PaletteColors.successMark().withValues(alpha: 0.45)
              : PaletteColors.buttonBorder(),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9.0, 4.0, 9.0, 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLinked) ...[
              Container(
                width: 5.0,
                height: 5.0,
                decoration: BoxDecoration(
                  color: PaletteColors.successMark(),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5.0),
            ],
            CustomText(
              text: (isLinked ? 'health.linked' : 'health.unlinked')
                  .tr()
                  .toUpperCase(),
              style: TextTypography.mono(
                fontSize: 9.0,
                letterSpacing: 0.72,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthCandidateTile extends StatelessWidget {
  final HealthActivityImportCandidate candidate;
  final bool selected;
  final VoidCallback onTap;

  const _HealthCandidateTile({
    required this.candidate,
    required this.selected,
    required this.onTap,
  });

  String get _glyph {
    return switch (candidate.workoutType) {
      HealthWorkoutActivityType.BIKING => ImageConstants.healthRide,
      HealthWorkoutActivityType.WALKING ||
      HealthWorkoutActivityType.HIKING => ImageConstants.healthWalk,
      _ => ImageConstants.healthRun,
    };
  }

  String _meta(BuildContext context) {
    final start = candidate.start;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(start.year, start.month, start.day);
    final dayLabel = day == today
        ? 'health.today'.tr()
        : day == today.subtract(const Duration(days: 1))
        ? 'health.yesterday'.tr()
        : DateFormat.MMMd(context.locale.toString()).format(start);
    final time = DateFormat.Hm(context.locale.toString()).format(start);
    final minutes = candidate.duration.inMinutes;
    final distance = candidate.distanceMeters;
    final parts = <String>['$dayLabel, $time', '$minutes min'];
    if (distance != null && distance > 0) {
      parts.add('${(distance / 1000).toStringAsFixed(1)} km');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final accent = selected
        ? PaletteColors.navBarItemActive().withValues(alpha: 0.72)
        : PaletteColors.buttonBorderAlternative();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected
            ? PaletteColors.moduleSelected()
            : PaletteColors.elevatedSurface(),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: accent),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12.0, 11.0, 12.0, 11.0),
        child: Row(
          children: [
            CustomCheckBox(
              value: selected,
              onTap: (_) => onTap(),
              options: const CustomCheckBoxOptions(
                size: 22.0,
                padding: EdgeInsets.zero,
                borderRadius: 6.0,
              ),
            ),
            const SizedBox(width: 10.0),
            Expanded(
              child: GestureDetector(
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Container(
                      width: 38.0,
                      height: 38.0,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? PaletteColors.navBarItemActive().withValues(
                                alpha: 0.12,
                              )
                            : PaletteColors.navBar(),
                        borderRadius: BorderRadius.circular(11.0),
                      ),
                      child: SvgPicture.asset(
                        _glyph,
                        width: 18.0,
                        height: 18.0,
                        colorFilter: ColorFilter.mode(
                          selected
                              ? PaletteColors.accentSoft()
                              : PaletteColors.textSoft(),
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: candidate.activityTypeLabel,
                            style: TextTypography.semiBold14().copyWith(
                              color: PaletteColors.text(),
                            ),
                            maxLines: 1,
                            isVerticalCentered: false,
                          ),
                          CustomText(
                            text: _meta(context),
                            style: TextTypography.regular12().copyWith(
                              fontSize: 11.0,
                              color: PaletteColors.textGray(),
                            ),
                            maxLines: 1,
                            isVerticalCentered: false,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: selected
                            ? PaletteColors.navBarItemActive().withValues(
                                alpha: 0.12,
                              )
                            : PaletteColors.navBar(),
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(7.0, 4.0, 7.0, 4.0),
                        child: CustomText(
                          text: candidate.activityTypeLabel.toUpperCase(),
                          style: TextTypography.mono(
                            fontSize: 9.0,
                            letterSpacing: 0.72,
                            color: selected
                                ? PaletteColors.accentSoft()
                                : PaletteColors.meta(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthEmptyState extends StatelessWidget {
  const _HealthEmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20.0, 40.0, 20.0, 44.0),
      child: Column(
        children: [
          Container(
            width: 48.0,
            height: 48.0,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: PaletteColors.elevatedSurface(),
              shape: BoxShape.circle,
              border: Border.all(color: PaletteColors.buttonBorder()),
            ),
            child: SvgPicture.asset(
              ImageConstants.check,
              width: 22.0,
              height: 22.0,
              colorFilter: ColorFilter.mode(
                PaletteColors.successInk(),
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          CustomText(
            text: 'health.empty_title'.tr(),
            style: TextTypography.semiBold14().copyWith(
              color: PaletteColors.text(),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4.0),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth:
                  '0'
                      .calculateSize(
                        style: TextTypography.regular12().copyWith(height: 1.4),
                      )
                      .width *
                  24,
            ),
            child: CustomText(
              text: 'health.empty_hint'.tr(),
              style: TextTypography.regular12().copyWith(
                height: 1.4,
                color: PaletteColors.textGray(),
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }
}
