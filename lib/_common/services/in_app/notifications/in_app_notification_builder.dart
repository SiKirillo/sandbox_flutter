part of 'in_app_notification_provider.dart';

/// Banner host mounted once in the root stack.
///
/// Do not put this widget inside a screen. A warning stays 10 seconds; other
/// tones stay 4. An important head replaces the banner that is already showing.
class InAppNotificationBuilder extends StatefulWidget {
  const InAppNotificationBuilder({super.key});

  @override
  State<InAppNotificationBuilder> createState() => _InAppNotificationBuilderState();
}

class _InAppNotificationBuilderState extends State<InAppNotificationBuilder> {
  final _successDuration = Duration(milliseconds: 4200);
  final _warningDuration = Duration(milliseconds: 10000);
  final _delayDuration = Duration(milliseconds: 50);

  final _provider = locator<InAppNotificationProvider>();
  InAppNotificationData? _inAppNotification;
  bool _isShowing = false;

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onProviderListener);
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderListener);
    super.dispose();
  }

  Future<void> _onProviderListener() async {
    final nextNotification = _provider.notification;
    if (_inAppNotification?.isEqual(nextNotification) == true) {
      return;
    }

    if (nextNotification == null && _inAppNotification == null) {
      return;
    }

    if (nextNotification?.isImportant == true && _inAppNotification != null) {
      await _onRemoveNotificationHandler(_inAppNotification!);
      return;
    }

    if (nextNotification != null) {
      if (_inAppNotification == null) {
        await _onShowNotificationHandler(nextNotification);
      } else {
        await _onReplaceNotificationHandler(nextNotification);
      }
    }
  }

  Future<void> _onShowNotificationHandler(InAppNotificationData notification) async {
    if (_inAppNotification != null) {
      return;
    }

    if (mounted) {
      setState(() {
        _inAppNotification = notification;
        _isShowing = true;
      });
    }

    if (notification.type == InAppNotificationType.warning) {
      await Future.delayed(_warningDuration);
    } else {
      await Future.delayed(_successDuration);
    }

    await _onRemoveNotificationHandler(notification);
  }

  Future<void> _onRemoveNotificationHandler(InAppNotificationData notification) async {
    if (_inAppNotification?.isEqual(notification) != true) {
      return;
    }

    await _onHideNotificationHandler();
    if (mounted) {
      setState(() {
        _inAppNotification = null;
      });
    }

    await Future.delayed(_delayDuration);
    _provider.removeNotification(notification);
  }

  Future<void> _onReplaceNotificationHandler(InAppNotificationData inAppNotification) async {
    await _onHideNotificationHandler();
    if (mounted) {
      setState(() {
        _inAppNotification = null;
      });
    }

    await Future.delayed(_delayDuration);
    _onShowNotificationHandler(inAppNotification);
  }

  Future<void> _onHideNotificationHandler() async {
    if (mounted) {
      setState(() {
        _isShowing = false;
      });
    }

    await Future.delayed(OtherConstants.defaultAnimationDuration);
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: _InAppNotificationWidget(
        notification: _inAppNotification,
        isShowing: _isShowing,
        onDismiss: _inAppNotification != null
            ? () => _onRemoveNotificationHandler(_inAppNotification!)
            : null,
      ),
    );
  }
}

class _InAppNotificationWidget extends StatelessWidget {
  final InAppNotificationData? notification;
  final bool isShowing;
  final VoidCallback? onDismiss;

  const _InAppNotificationWidget({
    required this.notification,
    required this.isShowing,
    this.onDismiss,
  });

  Color _markColor() {
    switch (notification?.type) {
      case InAppNotificationType.warning:
        return PaletteColors.textOrange();
      case InAppNotificationType.info:
        return PaletteColors.navBarItemActive();
      case InAppNotificationType.success:
      case null:
        return PaletteColors.successMark();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = notification;
    if (data == null) {
      return const SizedBox.shrink();
    }

    final title = data.title;
    final message = data.message;

    return AnimatedOpacity(
      duration: OtherConstants.defaultAnimationDuration,
      opacity: isShowing ? 1.0 : 0.0,
      child: AnimatedSlide(
        duration: OtherConstants.defaultAnimationDuration,
        offset: isShowing ? Offset.zero : const Offset(0.0, -0.15),
        child: Container(
          /// Mockup `.inapp-note`: top inset ~52, side 10, radius 12, notice border.
          margin: EdgeInsets.fromLTRB(
            10.0,
            MediaQuery.paddingOf(context).top + 8.0,
            10.0,
            0.0,
          ),
          padding: const EdgeInsets.fromLTRB(12.0, 12.0, 8.0, 12.0),
          decoration: BoxDecoration(
            color: PaletteColors.inAppNotificationBG(),
            borderRadius: const BorderRadius.all(Radius.circular(12.0)),
            border: Border.all(color: PaletteColors.noticeBorder()),
            boxShadow: [
              BoxShadow(
                color: PaletteColors.textBlack().withValues(alpha: 0.5),
                blurRadius: 36.0,
                offset: const Offset(0.0, 16.0),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Container(
                  width: 8.0,
                  height: 8.0,
                  decoration: BoxDecoration(
                    color: _markColor(),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: message is Widget
                    ? message
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (title != null && title.isNotEmpty)
                            CustomText(
                              text: title,
                              style: TextTypography.semiBold14().copyWith(
                                fontSize: 13.0,
                                height: 1.3,
                                color: PaletteColors.text(),
                              ),
                              maxLines: 2,
                              isVerticalCentered: false,
                            ),
                          if (title != null && title.isNotEmpty)
                            const SizedBox(height: 2.0),
                          CustomText(
                            text: message as String,
                            style: TextTypography.regular12().copyWith(
                              height: 1.35,
                              color: title != null && title.isNotEmpty
                                  ? PaletteColors.textSoft()
                                  : PaletteColors.inAppNotificationText(),
                            ),
                            maxLines: 4,
                            isVerticalCentered: false,
                          ),
                        ],
                      ),
              ),
              GestureDetector(
                onTap: onDismiss,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 40.0,
                  height: 40.0,
                  child: Icon(
                    Icons.close,
                    size: 18.0,
                    color: PaletteColors.textGray(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
