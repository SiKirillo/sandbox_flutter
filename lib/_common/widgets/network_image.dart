part of '../common.dart';

/// Loads the file shown by [CustomNetworkImage].
///
/// Returns a [Failure] or a [File]. The widget does not choose the URL, the
/// cache, or the auth header; the caller does.
typedef CustomNetworkImageCallback = Future<dartz.Either<Failure, File>> Function();
/// Called when [CustomNetworkImage] finishes a load.
///
/// On success the [File] and its decoded size are passed. On failure the file
/// is null and the size is the placeholder size.
typedef CustomNetworkImageOnFinish = void Function(File?, Size);

/// Image loaded by a caller-supplied request. Replaces [Image.network].
///
/// Use [CustomNetworkImage]. Do not use [Image.network]. [onRequest] returns
/// a [File] or a [Failure], and a failure keeps the placeholder. [onFinish]
/// reports the decoded size so a parent can reserve space.
class CustomNetworkImage extends StatefulWidget {
  final double? height, width;
  final BoxConstraints? constraints;
  final double placeholderHeight, placeholderWidth;
  final BorderRadiusGeometry borderRadius;
  final BoxFit? fit;
  final CustomNetworkImageCallback onRequest;
  final CustomNetworkImageOnFinish? onFinish;

  const CustomNetworkImage({
    super.key,
    this.height,
    this.width,
    this.constraints,
    this.placeholderHeight = 54.0,
    this.placeholderWidth = 54.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(10.0)),
    this.fit = BoxFit.contain,
    required this.onRequest,
    this.onFinish,
  });

  @override
  State<CustomNetworkImage> createState() => _CustomNetworkImageState();
}

class _CustomNetworkImageState extends State<CustomNetworkImage> {
  File? _image;
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    widget.onRequest().then((response) {
      return response.fold(
        (failure) {
          if (mounted) {
            setState(() {
              _failure = failure;
            });
          }

          if (mounted && widget.onFinish != null) {
            widget.onFinish!(null, Size(widget.placeholderWidth, widget.placeholderHeight));
          }
        },
        (result) {
          if (mounted) {
            setState(() {
              _image = result;
            });
          }

          if (widget.onFinish != null) {
            decodeImageFromList(result.readAsBytesSync()).then((image) {
              if (mounted && widget.onFinish != null) {
                widget.onFinish!(_image, Size(image.width.toDouble(), image.height.toDouble()));
              }
            });
          }
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_image != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius,
        child: Container(
          constraints: widget.constraints,
          child: Image.file(
            _image!,
            errorBuilder: (_, error, stacktrace) {
              return Container(
                height: widget.placeholderHeight,
                width: widget.placeholderWidth,
                decoration: BoxDecoration(
                  color: PaletteColors.textFieldBorder(),
                  borderRadius: widget.borderRadius,
                ),
              );
            },
            height: widget.height,
            width: widget.width,
            fit: widget.fit,
          ),
        ),
      );
    }

    return SizedBox(
      height: widget.placeholderHeight,
      width: widget.placeholderWidth,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: widget.placeholderHeight,
            width: widget.placeholderWidth,
            decoration: BoxDecoration(
              color: PaletteColors.textFieldBorder(),
              borderRadius: widget.borderRadius,
            ),
          ),
          if (_failure != null)
            Center(
              child: SvgPicture.asset(
                ImageConstants.check,
                height: 20.0,
                width: 20.0,
              ),
            )
          else if (_image == null)
            Center(
              child: CustomProgressIndicator.simple(
                size: math.max(widget.placeholderWidth * 0.3, 20.0),
              ),
            ),
        ],
      ),
    );
  }
}
