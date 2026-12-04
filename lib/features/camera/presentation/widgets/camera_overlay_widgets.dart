part of '../../camera.dart';

class CameraLoadingView extends StatelessWidget {
  const CameraLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Container(
            color: ColorConstants.cameraOverlayBG(),
          ),
        ),
        Center(
          child: CustomProgressIndicator(),
        ),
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
          child: Container(
            color: ColorConstants.cameraOverlayBG(),
          ),
        ),
        Center(
          child: Padding(
            padding: EdgeInsets.fromLTRB(40.0, 0.0, 40.0, 0.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: 'camera.no_cameras.label'.tr(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: ColorConstants.textWhite(),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: 12.0),
                CustomText(
                  text: 'camera.no_cameras.description'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: ColorConstants.textWhite().withValues(alpha: 0.5),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: 20.0),
                CustomTextButton(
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
          child: Container(
            color: ColorConstants.cameraOverlayBG(),
          ),
        ),
        Center(
          child: Padding(
            padding: EdgeInsets.fromLTRB(40.0, 0.0, 40.0, 0.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: 'camera.no_permission.label'.tr(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: ColorConstants.textWhite(),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: 12.0),
                CustomText(
                  text: 'camera.no_permission.description'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: ColorConstants.textWhite().withValues(alpha: 0.5),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                SizedBox(height: 20.0),
                CustomTextButton(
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
  final IconData flashIcon;
  final VoidCallback onToggleFlash;
  final bool showGridButton;
  final bool isGridShowed;
  final VoidCallback? onToggleGrid;
  final bool isOrientationLocked;
  final VoidCallback onToggleOrientation;
  final bool showOrientationButton;

  const CameraTopOverlay({
    super.key,
    required this.orientation,
    required this.flashIcon,
    required this.onToggleFlash,
    this.showGridButton = false,
    this.isGridShowed = false,
    this.onToggleGrid,
    required this.isOrientationLocked,
    required this.onToggleOrientation,
    this.showOrientationButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: orientation == Orientation.portrait
          ? EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 0.0)
          : EdgeInsets.fromLTRB(0.0, 12.0, 0.0, 12.0),
      color: ColorConstants.cameraBG(),
      child: Flex(
        direction: orientation == Orientation.portrait ? Axis.horizontal : Axis.vertical,
        children: [
          CustomIconButton(
            content: Icon(
              flashIcon,
              size: 30.0,
              color: ColorConstants.cameraButtonWhite(),
            ),
            onTap: onToggleFlash,
            options: CustomButtonOptions(
              size: 48.0,
              padding: EdgeInsets.zero,
              splashColor: ColorConstants.cameraButtonWhite().withValues(alpha: 0.2),
            ),
          ),
          if (showGridButton && onToggleGrid != null) ...[
            SizedBox.square(dimension: 12.0),
            CustomIconButton(
              content: Icon(
                isGridShowed ? Icons.grid_on : Icons.grid_off,
                size: 30.0,
                color: ColorConstants.cameraButtonWhite(),
              ),
              onTap: onToggleGrid!,
              options: CustomButtonOptions(
                size: 48.0,
                padding: EdgeInsets.zero,
                splashColor: ColorConstants.cameraButtonWhite().withValues(alpha: 0.2),
              ),
            ),
          ],
          Spacer(),
          if (showOrientationButton) ...[
            SizedBox.square(dimension: 20.0),
            CustomIconButton(
              content: Transform.rotate(
                angle: isOrientationLocked ? 0.0 : math.pi / 4.0,
                child: Icon(
                  isOrientationLocked ? Icons.sync_disabled : Icons.sync,
                  size: 30.0,
                  color: ColorConstants.cameraButtonWhite(),
                ),
              ),
              onTap: onToggleOrientation,
              options: CustomButtonOptions(
                size: 48.0,
                padding: EdgeInsets.zero,
                splashColor: ColorConstants.cameraButtonWhite().withValues(alpha: 0.2),
              ),
            ),
          ],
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
  final bool showSendButton;
  final double? confirmButtonBorderSize;

  const CameraBottomOverlay({
    super.key,
    required this.orientation,
    required this.offset,
    this.onTakePicture,
    this.onSendCodes,
    this.showSendButton = false,
    this.confirmButtonBorderSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: orientation == Orientation.portrait
          ? EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 0.0)
          : EdgeInsets.fromLTRB(0.0, 12.0, 0.0, 12.0),
      color: ColorConstants.cameraBG(),
      child: Transform.translate(
        offset: offset,
        child: LayoutBuilder(
          builder: (_, constraints) {
            final shortestSide = math.min(constraints.maxHeight, constraints.maxWidth);
            final actionButtonSize = (shortestSide * 0.8).clamp(80.0, 100.0);

            return Flex(
              direction: orientation == Orientation.portrait ? Axis.horizontal : Axis.vertical,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (onTakePicture != null) ...[
                  Spacer(),
                  CameraActionButton(
                    size: actionButtonSize,
                    onTap: onTakePicture!,
                  ),
                  Spacer(),
                ],
                if (showSendButton && onSendCodes != null) ...[
                  Builder(
                    builder: (_) {
                      final borderSize = confirmButtonBorderSize ?? shortestSide.clamp(80.0, 100.0);
                      final buttonSize = borderSize * 0.6;

                      return CustomIconButton(
                        content: SvgPicture.asset(
                          ImageConstants.success,
                          height: buttonSize,
                          width: buttonSize,
                          fit: BoxFit.fill,
                        ),
                        onTap: onSendCodes!,
                        options: CustomButtonOptions(
                          size: buttonSize,
                          padding: EdgeInsets.zero,
                        ),
                      );
                    },
                  ),
                ],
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

  const CameraActionButton({
    super.key,
    required this.size,
    required this.onTap,
  }) : assert(size >= 0.0);

  @override
  State<CameraActionButton> createState() => CameraActionButtonState();
}

class CameraActionButtonState extends State<CameraActionButton> with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.9), weight: 50.0),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 50.0),
    ]).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeIn));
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
                    color: ColorConstants.cameraButtonWhite(),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  height: widget.size - 8.0,
                  width: widget.size - 8.0,
                  decoration: BoxDecoration(
                    color: ColorConstants.cameraButtonBlack(),
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  height: widget.size - 16.0,
                  width: widget.size - 16.0,
                  decoration: BoxDecoration(
                    color: ColorConstants.cameraButtonWhite(),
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

class CameraFocusAreaState extends State<CameraFocusArea> with SingleTickerProviderStateMixin {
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

    _scaleAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 20.0),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 80.0),
    ]).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeIn));

    _opacityAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20.0),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.5), weight: 10.0),
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.0), weight: 10.0),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.5), weight: 10.0),
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.0), weight: 10.0),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20.0),
    ]).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeIn));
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
                color: ColorConstants.cameraFocusArea().withValues(alpha: _opacityAnimation.value),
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
  const CameraScannerArea({super.key});

  @override
  State<CameraScannerArea> createState() => CameraScannerAreaState();
}

class CameraScannerAreaState extends State<CameraScannerArea> with SingleTickerProviderStateMixin {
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
        tween: ColorTween(begin: ColorConstants.cameraScannerArea(), end: ColorConstants.cameraScannerSuccess()),
        weight: 20.0,
      ),
      TweenSequenceItem(
        tween: ColorTween(begin: ColorConstants.cameraScannerSuccess(), end: ColorConstants.cameraScannerSuccess()),
        weight: 60.0,
      ),
      TweenSequenceItem(
        tween: ColorTween(begin: ColorConstants.cameraScannerSuccess(), end: ColorConstants.cameraScannerArea()),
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
          height: 200.0,
          width: 200.0,
          decoration: BoxDecoration(
            border: Border.all(color: _colorAnimation.value ?? ColorConstants.cameraScannerArea(), width: 3.0),
            borderRadius: BorderRadius.all(Radius.circular(12.0)),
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
              color: color ?? ColorConstants.cameraGridOverlay(),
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
    this.color = Colors.white,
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
    canvas.drawLine(Offset(right, bottom), Offset(right - length, bottom), paint);
    canvas.drawLine(Offset(right, bottom), Offset(right, bottom - length), paint);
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
      child: Container(color: ColorConstants.cameraBlurOverlay()),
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

  Widget _buildTopOverlay(BuildContext context) {
    return Container(
      padding: orientation == Orientation.portrait
          ? EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 0.0)
          : EdgeInsets.fromLTRB(0.0, 12.0, 0.0, 12.0),
      color: ColorConstants.cameraBG(),
      child: Flex(
        direction: orientation == Orientation.portrait ? Axis.horizontal : Axis.vertical,
        children: [
          Spacer(),
          if (showOrientationButton) ...[
            SizedBox.square(dimension: 20.0),
            CustomIconButton(
              content: Transform.rotate(
                angle: isOrientationLocked ? 0.0 : math.pi / 4.0,
                child: Icon(
                  isOrientationLocked ? Icons.sync_disabled : Icons.sync,
                  size: 30.0,
                  color: ColorConstants.cameraButtonWhite(),
                ),
              ),
              onTap: onToggleOrientation,
              options: CustomButtonOptions(
                size: 48.0,
                padding: EdgeInsets.zero,
                splashColor: ColorConstants.cameraButtonWhite().withValues(alpha: 0.2),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomOverlay() {
    return Container(
      padding: orientation == Orientation.portrait
          ? EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 0.0)
          : EdgeInsets.fromLTRB(0.0, 12.0, 0.0, 12.0),
      color: ColorConstants.cameraBG(),
      child: Transform.translate(
        offset: offset,
        child: Flex(
          direction: orientation == Orientation.portrait ? Axis.horizontal : Axis.vertical,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            CustomIconButton(
              content: SvgPicture.asset(
                ImageConstants.alertTriangle,
                height: borderSize * 0.6,
                width: borderSize * 0.6,
                fit: BoxFit.fill,
              ),
              onTap: onCancel,
              options: CustomButtonOptions(
                size: borderSize * 0.6,
                padding: EdgeInsets.zero,
              ),
            ),
            CustomIconButton(
              content: SvgPicture.asset(
                ImageConstants.success,
                height: borderSize * 0.6,
                width: borderSize * 0.6,
                fit: BoxFit.fill,
              ),
              onTap: onSubmit,
              options: CustomButtonOptions(
                size: borderSize * 0.6,
                padding: EdgeInsets.zero,
              ),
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
          child: Container(
            color: ColorConstants.cameraBG(),
          ),
        ),
        Positioned.fill(
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: InteractiveViewer(
              maxScale: 5.0,
              minScale: 1.0,
              child: Image.file(
                File(image.path),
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
