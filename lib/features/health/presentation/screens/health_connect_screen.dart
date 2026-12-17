part of '../../health.dart';

class HealthConnectScreen extends StatefulWidget {
  static const routePath = '/health-connect';

  const HealthConnectScreen({super.key});

  @override
  State<HealthConnectScreen> createState() => _HealthConnectScreenState();
}

class _HealthConnectScreenState extends State<HealthConnectScreen> {
  bool _isBusy = false;
  String? _statusMessage;
  List<HealthActivityImportCandidate> _candidates = const [];

  HealthConnectService get _service => locator<HealthConnectService>();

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

  Future<void> _onEnsureReady() async {
    await _run(() async {
      final ready = await _service.ensureReady();
      setState(() {
        _statusMessage = ready.isReady ? 'health.ready'.tr() : ready.message;
      });
    });
  }

  Future<void> _onRefreshCandidates() async {
    await _run(() async {
      final ready = await _service.ensureReady();
      if (!ready.isReady) {
        setState(() => _statusMessage = ready.message);
        return;
      }

      final candidates = await _service.withAlreadyImportedStatus(
        await _service.readImportCandidates(),
      );

      setState(() {
        _candidates = candidates;
        _statusMessage = 'health.candidates_loaded'.tr(
          namedArgs: {'count': '${candidates.length}'},
        );
      });
    });
  }

  void _notifyImportResult(HealthImportResult result) {
    final notifications = locator<InAppNotificationProvider>();
    if (!result.isSuccess) {
      notifications.addNotification(
        InAppNotificationData.warning(
          message: result.errorMessage ?? 'health.import_error'.tr(),
        ),
      );
      return;
    }

    notifications.addNotification(
      InAppNotificationData.success(
        message: result.importedCount > 0
            ? 'health.import_success'.tr(namedArgs: {'count': '${result.importedCount}'})
            : 'health.import_empty'.tr(),
      ),
    );
  }

  String? get _currentPackageName {
    if (!locator.isRegistered<DeviceService>()) {
      return null;
    }
    
    return locator<DeviceService>().packageData.packageName;
  }

  Future<void> _onImportAll() async {
    await _run(() async {
      final result = await _service.importNewCandidates();
      _notifyImportResult(result);
      setState(() {
        _statusMessage = result.isSuccess
            ? 'health.import_success'.tr(namedArgs: {'count': '${result.count}'})
            : result.errorMessage;
      });
      await _onRefreshCandidates();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      appBar: CustomAppBar(
        content: 'health.title'.tr(),
      ),
      child: ListenableBuilder(
        listenable: _service,
        builder: (context, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: CustomText(text: 'health.auto_import'.tr()),
                      value: _service.isAutoImportEnabled,
                      onChanged: _isBusy
                          ? null
                          : (value) => unawaited(_service.setAutoImportEnabled(value)),
                    ),
                    const SizedBox(height: 8),
                    CustomButton(
                      content: 'health.ensure_ready'.tr(),
                      onTap: () => unawaited(_onEnsureReady()),
                      isDisabled: _isBusy,
                    ),
                    const SizedBox(height: 8),
                    CustomButton(
                      content: 'health.open_app'.tr(),
                      onTap: () => unawaited(_service.openHealthConnect()),
                      isDisabled: _isBusy,
                      options: const CustomButtonOptions(
                        variant: CustomButtonVariant.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomButton(
                      content: 'health.refresh_candidates'.tr(),
                      onTap: () => unawaited(_onRefreshCandidates()),
                      isDisabled: _isBusy,
                      options: const CustomButtonOptions(
                        variant: CustomButtonVariant.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomButton(
                      content: 'health.import_all'.tr(),
                      onTap: () => unawaited(_onImportAll()),
                      isDisabled: _isBusy,
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(_statusMessage!),
                    ],
                    if (_isBusy) ...[
                      const SizedBox(height: 12),
                      const Center(child: CircularProgressIndicator()),
                    ],
                  ],
                ),
              ),
              const CustomDivider(),
              Expanded(
                child: _candidates.isEmpty
                    ? Center(child: CustomText(text: 'health.no_candidates'.tr()))
                    : CustomListViewBuilder(
                        itemCount: _candidates.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final candidate = _candidates[index];
                          return CustomListTile(
                            title: candidate.activityTypeLabel,
                            subtitle: '${candidate.displaySourceName(currentPackageName: _currentPackageName)}\n${candidate.start} → ${candidate.end}',
                            trailing: CustomText(
                              text: candidate.alreadyImported
                                  ? 'health.imported'.tr()
                                  : (candidate.canImport ? 'health.ready_to_import'.tr() : 'health.unresolved'.tr()),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
