part of '../../camera.dart';

class PicturePreviewCard extends StatefulWidget {
  final File? file;
  final String? bytes;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final double height, width;
  final bool isPreviewOnly;
  final bool isWhiteTheme;
  final bool isError;
  final bool isSuccess;

  const PicturePreviewCard({
    super.key,
    this.file,
    this.bytes,
    this.onTap,
    this.onClear,
    this.height = 54.0,
    this.width = 54.0,
    this.isPreviewOnly = false,
    this.isWhiteTheme = false,
    this.isError = false,
    this.isSuccess = false,
  });

  const PicturePreviewCard.file({
    super.key,
    required this.file,
    this.bytes,
    this.onTap,
    this.onClear,
    this.height = 54.0,
    this.width = 54.0,
    this.isPreviewOnly = false,
    this.isWhiteTheme = false,
    this.isError = false,
    this.isSuccess = false,
  });

  const PicturePreviewCard.bytes({
    super.key,
    this.file,
    required this.bytes,
    this.onTap,
    this.onClear,
    this.height = 54.0,
    this.width = 54.0,
    this.isPreviewOnly = false,
    this.isWhiteTheme = false,
    this.isError = false,
    this.isSuccess = false,
  });

  @override
  State<PicturePreviewCard> createState() => _PicturePreviewCardState();
}

class _PicturePreviewCardState extends State<PicturePreviewCard> {
  File? _generatedFile;
  File? get image => _generatedFile ?? widget.file;

  @override
  void initState() {
    super.initState();
    if (widget.bytes != null) {
      locator<CameraRepository>().generateFileFromBytes(widget.bytes!).then((result) {
        setState(() {
          _generatedFile = result;
        });
      });
    }
  }

  Color _getBorderColor() {
    if (widget.file != null || widget.bytes != null) {
      if (widget.isError) {
        return ColorConstants.auditPhotoStatusError();
      }

      if (widget.isSuccess) {
        return ColorConstants.auditPhotoStatusSuccess();
      }

      return widget.isWhiteTheme
          ? Color(0xFF0A46B9).withValues(alpha: 0.5)
          : Color(0xFFFFFFFF).withValues(alpha: 0.5);
    }

    return widget.isWhiteTheme
        ? ColorConstants.cameraPictureCardBorderWhite()
        : ColorConstants.cameraPictureCardBorder();
  }

  Widget _buildImagePlaceholder() {
    if (image != null) {
      return ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(11.0)),
        child: Image.file(
          image!,
          fit: BoxFit.fill,
          gaplessPlayback: true,
          filterQuality: FilterQuality.low,
        ),
      );
    }

    if (widget.isPreviewOnly) {
      return Container();
    }

    return Padding(
      padding: EdgeInsets.all(11.0),
      child: SvgPicture.asset(
        widget.isWhiteTheme ? ImageConstants.plus : ImageConstants.plus,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: widget.onTap,
          child: Container(
            height: widget.height,
            width: widget.width,
            decoration: BoxDecoration(
              color: widget.isWhiteTheme ? ColorConstants.cameraPictureCardBGWhite() : ColorConstants.cameraPictureCardBG(),
              borderRadius: BorderRadius.circular(12.0),
              border: !widget.isPreviewOnly ? Border.all(
                color: _getBorderColor(),
              ) : null,
            ),
            child: _buildImagePlaceholder(),
          ),
        ),
        if (image != null && widget.onClear != null)
          Positioned(
            top: -4.0,
            right: -4.0,
            child: InkWell(
              onTap: widget.onClear!,
              child: SvgPicture.asset(
                ImageConstants.close,
              ),
            ),
          ),
      ],
    );
  }
}
