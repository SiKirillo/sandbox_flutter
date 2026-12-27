part of '../../camera.dart';

class CameraLoadingView extends StatelessWidget {
  const CameraLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Container(color: PaletteColors.cameraOverlayBG()),
        ),
        Center(child: CustomProgressIndicator()),
      ],
    );
  }
}

class CameraNoCamerasErrorView extends StatelessWidget {
  final VoidCallback onRequestPermission;

  const CameraNoCamerasErrorView({
    super.key,
    required this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Container(color: PaletteColors.cameraOverlayBG()),
        ),
        Center(
          child: Padding(
            padding: EdgeInsets.fromLTRB(40.0, 0.0, 40.0, 0.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: 'camera.no_cameras.label'.tr(),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: PaletteColors.textWhite()),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: 12.0),
                CustomText(
                  text: 'camera.no_cameras.description'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PaletteColors.textWhite().withValues(alpha: 0.5),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: 20.0),
                CustomButton.text(
                  content: 'camera.no_cameras.button'.tr(),
                  onTap: onRequestPermission,
                  isExpanded: false,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CameraPermissionErrorView extends StatelessWidget {
  final VoidCallback onRequestPermission;

  const CameraPermissionErrorView({
    super.key,
    required this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Container(color: PaletteColors.cameraOverlayBG()),
        ),
        Center(
          child: Padding(
            padding: EdgeInsets.fromLTRB(40.0, 0.0, 40.0, 0.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: 'camera.no_permission.label'.tr(),
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: PaletteColors.textWhite()),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: 12.0),
                CustomText(
                  text: 'camera.no_permission.description'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PaletteColors.textWhite().withValues(alpha: 0.5),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: 20.0),
                CustomButton.text(
                  content: 'camera.no_permission.button'.tr(),
                  onTap: onRequestPermission,
                  isExpanded: false,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CameraTopOverlay extends StatelessWidget {
  final Orientation orientation;
  final VoidCallback onToggleFlash;
  final bool flashActive;
  final bool showGridButton;
  final bool isGridShowed;
  final VoidCallback? onToggleGrid;
  final bool isOrientationLocked;
  final VoidCallback onToggleOrientation;
  final bool showOrientationButton;
  final String? title;
  final String? backLabel;
  final VoidCallback? onBack;

  const CameraTopOverlay({
    super.key,
    required this.orientation,
    required this.onToggleFlash,
    this.flashActive = false,
    this.showGridButton = false,
    this.isGridShowed = false,
    this.onToggleGrid,
    required this.isOrientationLocked,
    required this.onToggleOrientation,
    this.showOrientationButton = true,
    this.title,
    this.backLabel,
    this.onBack,
  });

  Widget _toggle({
    required Widget icon,
    required VoidCallback onTap,
    required bool active,
  }) {
    return CustomButton.icon(
      content: icon,
      onTap: onTap,
      options: CustomButtonOptions(
        size: 48.0,
        padding: EdgeInsets.zero,
        backgroundColor: active
            ? PaletteColors.cameraChip()
            : PaletteColors.transparent(),
        splashColor: PaletteColors.cameraButtonWhite().withValues(alpha: 0.2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = PaletteColors.cameraMuted();
    return Container(
      padding: orientation == Orientation.portrait
          ? EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0)
          : EdgeInsets.fromLTRB(0.0, 10.0, 0.0, 10.0),
      decoration: BoxDecoration(
        color: PaletteColors.cameraBG(),
        border: Border(
          bottom: orientation == Orientation.portrait
              ? BorderSide(color: PaletteColors.cameraLine())
              : BorderSide.none,
          right: orientation == Orientation.landscape
              ? BorderSide(color: PaletteColors.cameraLine())
              : BorderSide.none,
        ),
      ),
      child: Flex(
        direction: orientation == Orientation.portrait
            ? Axis.horizontal
            : Axis.vertical,
        children: [
          if (onBack != null)
            GestureDetector(
              onTap: onBack,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 48.0,
                  minHeight: 48.0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      ImageConstants.cameraBack,
                      width: 20.0,
                      height: 20.0,
                      colorFilter: ColorFilter.mode(muted, BlendMode.srcIn),
                    ),
                    if (backLabel != null)
                      CustomText(
                        text: backLabel!,
                        style: TextTypography.medium14().copyWith(color: muted),
                      ),
                  ],
                ),
              ),
            ),
          if (title != null) ...[
            SizedBox(width: 8.0),
            Expanded(
              child: CustomText(
                text: title!.toUpperCase(),
                style: TextTypography.mono(
                  fontSize: 9.0,
                  letterSpacing: 1.2,
                  color: muted,
                ),
                maxLines: 1,
              ),
            ),
          ] else
            Spacer(),
          _toggle(
            icon: SvgPicture.asset(
              ImageConstants.cameraFlash,
              width: 20.0,
              height: 20.0,
              colorFilter: ColorFilter.mode(
                flashActive ? PaletteColors.cameraInk() : muted,
                BlendMode.srcIn,
              ),
            ),
            onTap: onToggleFlash,
            active: flashActive,
          ),
          if (showGridButton && onToggleGrid != null)
            _toggle(
              icon: SvgPicture.asset(
                ImageConstants.cameraGrid,
                width: 20.0,
                height: 20.0,
                colorFilter: ColorFilter.mode(
                  isGridShowed ? PaletteColors.cameraInk() : muted,
                  BlendMode.srcIn,
                ),
              ),
              onTap: onToggleGrid!,
              active: isGridShowed,
            ),
          if (showOrientationButton)
            CustomButton.icon(
              content: Transform.rotate(
                angle: isOrientationLocked ? 0.0 : math.pi / 4.0,
                child: Icon(
                  isOrientationLocked ? Icons.sync_disabled : Icons.sync,
                  size: 20.0,
                  color: muted,
                ),
              ),
              onTap: onToggleOrientation,
              options: CustomButtonOptions(
                size: 48.0,
                padding: EdgeInsets.zero,
                splashColor: PaletteColors.cameraButtonWhite().withValues(
                  alpha: 0.2,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CameraBottomOverlay extends StatelessWidget {
  final Orientation orientation;
  final Offset offset;
  final VoidCallback? onTakePicture;
  final VoidCallback? onSendCodes;
  final VoidCallback? onOpenGallery;
  final String? galleryThumbAsset;
  final String? galleryThumbFile;
  final bool showSendButton;
  final double? confirmButtonBorderSize;
  final String? hint;

  const CameraBottomOverlay({
    super.key,
    required this.orientation,
    required this.offset,
    this.onTakePicture,
    this.onSendCodes,
    this.onOpenGallery,
    this.galleryThumbAsset,
    this.galleryThumbFile,
    this.showSendButton = false,
    this.confirmButtonBorderSize,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: orientation == Orientation.portrait
          ? EdgeInsets.fromLTRB(18.0, 8.0, 18.0, 12.0)
          : EdgeInsets.fromLTRB(8.0, 18.0, 12.0, 18.0),
      decoration: BoxDecoration(
        color: PaletteColors.cameraBG(),
        border: Border(
          top: orientation == Orientation.portrait
              ? BorderSide(color: PaletteColors.cameraLine())
              : BorderSide.none,
          left: orientation == Orientation.landscape
              ? BorderSide(color: PaletteColors.cameraLine())
              : BorderSide.none,
        ),
      ),
      child: Transform.translate(
        offset: offset,
        child: hint != null
            ? Center(
                child: CustomText(
                  text: hint!.toUpperCase(),
                  style: TextTypography.mono(
                    fontSize: 9.0,
                    letterSpacing: 0.8,
                    color: PaletteColors.cameraMuted(),
                  ),
                ),
              )
            : LayoutBuilder(
                builder: (_, constraints) {
                  return Flex(
                    direction: orientation == Orientation.portrait
                        ? Axis.horizontal
                        : Axis.vertical,
                    children: [
                      if (onOpenGallery != null)
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: onOpenGallery,
                              behavior: HitTestBehavior.opaque,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 48.0,
                                  minWidth: 48.0,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10.0),
                                      child: SizedBox(
                                        width: 42.0,
                                        height: 42.0,
                                        child: galleryThumbFile != null
                                            ? Image.file(
                                                File(galleryThumbFile!),
                                                fit: BoxFit.cover,
                                              )
                                            : Image.asset(
                                                galleryThumbAsset ??
                                                    ImageConstants.cameraDesk,
                                                fit: BoxFit.cover,
                                              ),
                                      ),
                                    ),
                                    SizedBox(width: 8.0),
                                    CustomText(
                                      text: 'camera.gallery'.tr(),
                                      style: TextTypography.semiBold12()
                                          .copyWith(
                                            color: PaletteColors.cameraMuted(),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        Spacer(),
                      if (onTakePicture != null)
                        CameraActionButton(size: 76.0, onTap: onTakePicture!),
                      if (showSendButton && onSendCodes != null)
                        CustomButton.icon(
                          content: SvgPicture.asset(
                            ImageConstants.success,
                            height: 28.0,
                            width: 28.0,
                          ),
                          onTap: onSendCodes!,
                          options: CustomButtonOptions(
                            size: 48.0,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      if (onOpenGallery != null || onTakePicture != null)
                        const Spacer(),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class CameraActionButton extends StatefulWidget {
  final double size;
  final VoidCallback onTap;

  const CameraActionButton({super.key, required this.size, required this.onTap})
    : assert(size >= 0.0);

  @override
  State<CameraActionButton> createState() => CameraActionButtonState();
}

class CameraActionButtonState extends State<CameraActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation =
        TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.9), weight: 50.0),
          TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 50.0),
        ]).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapHandler() {
    _animationController.forward(from: 0.0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (_, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTap: _onTapHandler,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: widget.size,
                  width: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: PaletteColors.cameraInk(),
                      width: 3.0,
                    ),
                  ),
                ),
                Container(
                  height: widget.size - 18.0,
                  width: widget.size - 18.0,
                  decoration: BoxDecoration(
                    color: PaletteColors.cameraInk(),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CameraFocusArea extends StatefulWidget {
  const CameraFocusArea({super.key});

  static double get calculateSize => 80.0;

  @override
  State<CameraFocusArea> createState() => CameraFocusAreaState();
}

class CameraFocusAreaState extends State<CameraFocusArea>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    _scaleAnimation =
        TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 20.0),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 80.0),
        ]).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
        );

    _opacityAnimation =
        TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20.0),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.5), weight: 10.0),
          TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.0), weight: 10.0),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.5), weight: 10.0),
          TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.0), weight: 10.0),
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20.0),
        ]).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void startAnimation() {
    _animationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (_, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            height: CameraFocusArea.calculateSize,
            width: CameraFocusArea.calculateSize,
            decoration: BoxDecoration(
              border: Border.all(
                color: PaletteColors.cameraFocusArea().withValues(
                  alpha: _opacityAnimation.value,
                ),
                width: 2.0,
              ),
            ),
          ),
        );
      },
    );
  }
}

class CameraScannerArea extends StatefulWidget {
  final double size;

  const CameraScannerArea({super.key, this.size = 200.0});

  @override
  State<CameraScannerArea> createState() => CameraScannerAreaState();
}

class CameraScannerAreaState extends State<CameraScannerArea>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _colorAnimation = TweenSequence<Color?>([
      TweenSequenceItem(
        tween: ColorTween(
          begin: PaletteColors.cameraScannerArea(),
          end: PaletteColors.cameraScannerSuccess(),
        ),
        weight: 20.0,
      ),
      TweenSequenceItem(
        tween: ColorTween(
          begin: PaletteColors.cameraScannerSuccess(),
          end: PaletteColors.cameraScannerSuccess(),
        ),
        weight: 60.0,
      ),
      TweenSequenceItem(
        tween: ColorTween(
          begin: PaletteColors.cameraScannerSuccess(),
          end: PaletteColors.cameraScannerArea(),
        ),
        weight: 20.0,
      ),
    ]).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void startAnimation() {
    _animationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (_, child) {
        return Container(
          height: widget.size,
          width: widget.size,
          decoration: BoxDecoration(
            border: Border.all(
              color: _colorAnimation.value ?? PaletteColors.cameraScannerArea(),
              width: 2.0,
            ),
            borderRadius: BorderRadius.all(Radius.circular(26.0)),
          ),
        );
      },
    );
  }
}

class CameraGridOverlay extends StatelessWidget {
  final int columns, rows;
  final Color? color;
  final double strokeWidth;

  const CameraGridOverlay({
    super.key,
    this.columns = 3,
    this.rows = 3,
    this.color,
    this.strokeWidth = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (_, constraints) {
          final cellHeight = constraints.maxHeight / rows;
          final cellWidth = constraints.maxWidth / columns;

          return CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _CameraGridPainter(
              columns: columns,
              rows: rows,
              cellHeight: cellHeight,
              cellWidth: cellWidth,
              color: color ?? PaletteColors.cameraGridOverlay(),
              strokeWidth: strokeWidth,
            ),
          );
        },
      ),
    );
  }
}

class _CameraGridPainter extends CustomPainter {
  final int columns, rows;
  final double cellHeight, cellWidth;
  final Color color;
  final double strokeWidth;

  const _CameraGridPainter({
    required this.rows,
    required this.columns,
    required this.color,
    required this.strokeWidth,
    required this.cellWidth,
    required this.cellHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    for (int i = 1; i < columns; i++) {
      final x = i * cellWidth;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (int i = 1; i < rows; i++) {
      final y = i * cellHeight;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CameraCornersOverlay extends StatelessWidget {
  final double length, thickness;
  final double padding;
  final Color color;

  const CameraCornersOverlay({
    super.key,
    this.length = 60.0,
    this.thickness = 4.0,
    this.padding = 0.0,
    this.color = const Color(0xDBFFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (_, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _CameraCornerPainter(
              length: length,
              thickness: thickness,
              padding: padding,
              color: color,
            ),
          );
        },
      ),
    );
  }
}

class _CameraCornerPainter extends CustomPainter {
  final double length, thickness;
  final double padding;
  final Color color;

  const _CameraCornerPainter({
    required this.length,
    required this.thickness,
    required this.padding,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final left = padding;
    final top = padding;
    final right = size.width - padding;
    final bottom = size.height - padding;

    canvas.drawLine(Offset(left, top), Offset(left + length, top), paint);
    canvas.drawLine(Offset(left, top), Offset(left, top + length), paint);
    canvas.drawLine(Offset(right, top), Offset(right - length, top), paint);
    canvas.drawLine(Offset(right, top), Offset(right, top + length), paint);
    canvas.drawLine(Offset(left, bottom), Offset(left + length, bottom), paint);
    canvas.drawLine(Offset(left, bottom), Offset(left, bottom - length), paint);
    canvas.drawLine(
      Offset(right, bottom),
      Offset(right - length, bottom),
      paint,
    );
    canvas.drawLine(
      Offset(right, bottom),
      Offset(right, bottom - length),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CameraBlurOverlay extends StatelessWidget {
  const CameraBlurOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
      child: Container(color: PaletteColors.cameraBlurOverlay()),
    );
  }
}

class CameraPicturePreviewOverlay extends StatelessWidget {
  final XFile image;
  final Orientation orientation;
  final bool isLandscapeLeft;
  final Offset offset;
  final double borderSize;
  final double aspectRatio;
  final bool isOrientationLocked;
  final bool showOrientationButton;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final VoidCallback onToggleOrientation;

  const CameraPicturePreviewOverlay({
    super.key,
    required this.image,
    required this.orientation,
    required this.isLandscapeLeft,
    required this.offset,
    required this.borderSize,
    required this.aspectRatio,
    required this.isOrientationLocked,
    required this.showOrientationButton,
    required this.onCancel,
    required this.onSubmit,
    required this.onToggleOrientation,
  });

  Widget _reviewAction({
    required VoidCallback onTap,
    required Color badge,
    required String icon,
    required String label,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72.0, minHeight: 72.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 58.0,
              height: 58.0,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
              child: SvgPicture.asset(
                icon,
                width: 26.0,
                height: 26.0,
                colorFilter: ColorFilter.mode(
                  PaletteColors.cameraPreviewBG(),
                  BlendMode.srcIn,
                ),
              ),
            ),
            SizedBox(height: 7.0),
            CustomText(
              text: label,
              style: TextTypography.semiBold12().copyWith(
                fontSize: 11.0,
                color: PaletteColors.cameraMuted(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopOverlay(BuildContext context) {
    return Container(
      padding: orientation == Orientation.portrait
          ? EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0)
          : EdgeInsets.fromLTRB(0.0, 10.0, 0.0, 10.0),
      decoration: BoxDecoration(
        color: PaletteColors.cameraBG(),
        border: Border(
          bottom: orientation == Orientation.portrait
              ? BorderSide(color: PaletteColors.cameraLine())
              : BorderSide.none,
        ),
      ),
      child: Flex(
        direction: orientation == Orientation.portrait
            ? Axis.horizontal
            : Axis.vertical,
        children: [
          GestureDetector(
            onTap: onCancel,
            behavior: HitTestBehavior.opaque,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: 48.0,
                minHeight: 48.0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    ImageConstants.cameraBack,
                    width: 20.0,
                    height: 20.0,
                    colorFilter: ColorFilter.mode(
                      PaletteColors.cameraMuted(),
                      BlendMode.srcIn,
                    ),
                  ),
                  CustomText(
                    text: 'demo.home.camera'.tr(),
                    style: TextTypography.medium14().copyWith(
                      color: PaletteColors.cameraMuted(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.0),
          Expanded(
            child: CustomText(
              text: 'camera.photo'.tr().toUpperCase(),
              style: TextTypography.mono(
                fontSize: 9.0,
                letterSpacing: 1.2,
                color: PaletteColors.cameraMuted(),
              ),
            ),
          ),
          if (showOrientationButton)
            CustomButton.icon(
              content: Transform.rotate(
                angle: isOrientationLocked ? 0.0 : math.pi / 4.0,
                child: Icon(
                  isOrientationLocked ? Icons.sync_disabled : Icons.sync,
                  size: 20.0,
                  color: PaletteColors.cameraMuted(),
                ),
              ),
              onTap: onToggleOrientation,
              options: CustomButtonOptions(
                size: 48.0,
                padding: EdgeInsets.zero,
                splashColor: PaletteColors.cameraButtonWhite().withValues(
                  alpha: 0.2,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomOverlay() {
    return Container(
      padding: orientation == Orientation.portrait
          ? EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 10.0)
          : EdgeInsets.fromLTRB(10.0, 16.0, 18.0, 16.0),
      decoration: BoxDecoration(
        color: PaletteColors.cameraBG(),
        border: Border(
          top: orientation == Orientation.portrait
              ? BorderSide(color: PaletteColors.cameraLine())
              : BorderSide.none,
        ),
      ),
      child: Transform.translate(
        offset: offset,
        child: Flex(
          direction: orientation == Orientation.portrait
              ? Axis.horizontal
              : Axis.vertical,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _reviewAction(
              onTap: onCancel,
              badge: PaletteColors.textOrange(),
              icon: ImageConstants.reviewDiscard,
              label: 'camera.discard'.tr(),
            ),
            SizedBox(
              width: orientation == Orientation.portrait ? 54.0 : 0.0,
              height: orientation == Orientation.portrait ? 0.0 : 54.0,
            ),
            _reviewAction(
              onTap: onSubmit,
              badge: PaletteColors.successMark(),
              icon: ImageConstants.check,
              label: 'camera.use_photo'.tr(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    late Widget topOverlay;
    if (orientation == Orientation.portrait) {
      topOverlay = Positioned(
        top: 0.0,
        left: 0.0,
        right: 0.0,
        height: borderSize,
        child: _buildTopOverlay(context),
      );
    } else {
      topOverlay = Positioned(
        top: 0.0,
        bottom: 0.0,
        left: isLandscapeLeft ? 0.0 : null,
        right: isLandscapeLeft ? null : 0.0,
        width: borderSize,
        child: _buildTopOverlay(context),
      );
    }

    late Widget bottomOverlay;
    if (orientation == Orientation.portrait) {
      bottomOverlay = Positioned(
        bottom: 0.0,
        left: 0.0,
        right: 0.0,
        height: borderSize,
        child: _buildBottomOverlay(),
      );
    } else {
      bottomOverlay = Positioned(
        top: 0.0,
        bottom: 0.0,
        left: isLandscapeLeft ? null : 0.0,
        right: isLandscapeLeft ? 0.0 : null,
        width: borderSize,
        child: _buildBottomOverlay(),
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: Container(color: PaletteColors.cameraPreviewBG()),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360.0),
                child: AspectRatio(
                  aspectRatio: 591 / 788,
                  child: InteractiveViewer(
                    maxScale: 5.0,
                    minScale: 1.0,
                    child: Image.file(
                      File(image.path),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        topOverlay,
        bottomOverlay,
      ],
    );
  }
}

/// Mockup gallery sheet: three stills plus a file picker.
class CameraGallerySheet extends StatelessWidget {
  final ValueChanged<String> onPickAsset;
  final VoidCallback onPickFile;

  const CameraGallerySheet({
    super.key,
    required this.onPickAsset,
    required this.onPickFile,
  });

  Widget _item(BuildContext context, String asset, String label) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        onPickAsset(asset);
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: PaletteColors.divider()),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.0),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(asset, fit: BoxFit.cover),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(6.0, 5.0, 6.0, 5.0),
                  color: PaletteColors.coverChip(),
                  child: CustomText(
                    text: label,
                    style: TextTypography.semiBold10().copyWith(
                      color: PaletteColors.cameraInk(),
                    ),
                    textAlign: TextAlign.start,
                    isVerticalCentered: false,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mockup `.gallery-panel`: surface fill, left title, close, file button.
    return ColoredBox(
      color: PaletteColors.elevatedSurface(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 18.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: CustomText(
                    text: 'camera.choose_photo'.tr(),
                    style: TextTypography.bold18().copyWith(
                      color: PaletteColors.text(),
                    ),
                    isVerticalCentered: false,
                  ),
                ),
                CustomButton.icon(
                  content: SvgPicture.asset(
                    ImageConstants.close,
                    height: 18.0,
                    width: 18.0,
                    colorFilter: ColorFilter.mode(
                      PaletteColors.text(),
                      BlendMode.srcIn,
                    ),
                  ),
                  onTap: () => Navigator.of(context).pop(),
                  options: const CustomButtonOptions(
                    size: 48.0,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.0),
            CustomText(
              text: 'camera.choose_photo_hint'.tr(),
              style: TextTypography.regular12().copyWith(
                color: PaletteColors.textSoft(),
              ),
              maxLines: 2,
              isVerticalCentered: false,
            ),
            SizedBox(height: 14.0),
            Row(
              children: [
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: _item(
                      context,
                      ImageConstants.cameraDesk,
                      'camera.still_desk'.tr(),
                    ),
                  ),
                ),
                SizedBox(width: 8.0),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: _item(
                      context,
                      ImageConstants.cameraKeyboard,
                      'camera.still_keyboard'.tr(),
                    ),
                  ),
                ),
                SizedBox(width: 8.0),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: _item(
                      context,
                      ImageConstants.cameraCables,
                      'camera.still_cables'.tr(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.0),
            CustomButton(
              content: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    ImageConstants.cameraImage,
                    height: 18.0,
                    width: 18.0,
                    colorFilter: ColorFilter.mode(
                      PaletteColors.text(),
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 8.0),
                  CustomText(
                    text: 'camera.open_file'.tr(),
                    style: TextTypography.semiBold12().copyWith(
                      fontSize: 13.0,
                      color: PaletteColors.text(),
                    ),
                    isVerticalCentered: false,
                  ),
                ],
              ),
              onTap: () {
                Navigator.of(context).pop();
                onPickFile();
              },
              type: CustomButtonType.bordered,
              options: CustomButtonOptions(
                height: 48.0,
                borderRadius: const BorderRadius.all(Radius.circular(10.0)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
