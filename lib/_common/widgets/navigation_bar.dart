part of '../common.dart';

/// Project bottom bar. Replaces [NavigationBar] and [BottomNavigationBar].
///
/// Use [CustomNavigationBar]. Do not use those Material bars. The bar adds
/// the bottom view padding itself, so it must not sit inside another bottom
/// [SafeArea]. [NavigationBarData.showNotificationPoint] draws a badge on that item.
class CustomNavigationBar extends StatelessWidget {
  final List<NavigationBarData> items;
  final int currentIndex;
  final CustomNavigationBarType type;
  final ValueChanged<int> onSelect;

  const CustomNavigationBar({
    super.key,
    required this.items,
    this.currentIndex = 0,
    this.type = CustomNavigationBarType.white,
    required this.onSelect,
  }) : assert(items.length >= 1),
       assert(currentIndex >= 0),
       assert(currentIndex < items.length);

  @override
  Widget build(BuildContext context) {
    return Container(
      height:
          SizeConstants.defaultNavigationBarSize +
          MediaQuery.viewPaddingOf(context).bottom,
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: PaletteColors.navigationBarBG(type),
        border: Border(top: BorderSide(color: PaletteColors.buttonBorder())),
      ),
      child: Row(
        mainAxisAlignment: SizeConstants.isMobile(context: context)
            ? MainAxisAlignment.spaceEvenly
            : MainAxisAlignment.center,
        spacing: SizeConstants.isMobile(context: context)
            ? 0.0
            : MediaQuery.sizeOf(context).width * 0.05,
        children: items.indexed.map((item) {
          return Stack(
            children: [
              _NavigationBarItem(
                item: item.$2,
                onSelect: () => onSelect(item.$1),
                isSelected: currentIndex == item.$1,
                type: type,
              ),
              if (item.$2.showNotificationPoint)
                Positioned(
                  top: 5,
                  right: 15,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child:
                        (item.$2.countNotifications != null &&
                            item.$2.countNotifications! > 0)
                        ? Text(
                            '${item.$2.countNotifications}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          )
                        : null,
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

/// Background role for [CustomNavigationBar], resolved by the palette.
///
/// `white` and `blue` are the two chrome colors. They are not raw [Color] values.
enum CustomNavigationBarType { white, blue }

/// One destination in [CustomNavigationBar].
///
/// [icon] must be an asset [String], an [Icon], or an [Image]. [countNotifications]
/// is drawn only when [showNotificationPoint] is true and the count is positive.
class NavigationBarData {
  final String label;
  final Object icon;
  final bool showNotificationPoint;
  final int? countNotifications;

  const NavigationBarData({
    required this.label,
    required this.icon,
    this.showNotificationPoint = false,
    this.countNotifications,
  }) : assert(icon is String || icon is Icon || icon is Image);
}

class _NavigationBarItem extends StatefulWidget {
  final NavigationBarData item;
  final VoidCallback onSelect;
  final bool isSelected;
  final CustomNavigationBarType type;

  const _NavigationBarItem({
    required this.item,
    required this.onSelect,
    required this.isSelected,
    required this.type,
  });

  @override
  State<_NavigationBarItem> createState() => _NavigationBarItemState();
}

class _NavigationBarItemState extends State<_NavigationBarItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );

    if (widget.isSelected) {
      _animationController.forward(from: 1.0);
    }
  }

  @override
  void didUpdateWidget(covariant _NavigationBarItem oldWidget) {
    if (widget.isSelected) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }

    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (_, child) {
        return GestureDetector(
          onTap: widget.onSelect,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width / 5.0,
              minWidth: 74.0,
              minHeight: SizeConstants.defaultNavigationBarSize,
            ),
            color: PaletteColors.transparent(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Opacity(
                    opacity: _animationController.value,
                    child: Container(
                      width: 28.0,
                      height: 3.0,
                      decoration: BoxDecoration(
                        color: PaletteColors.navBarItemActive(),
                        borderRadius: BorderRadius.circular(3.0),
                      ),
                    ),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _NavigationBarIcon(
                      animation: ColorTween(
                        begin: PaletteColors.navigationBarDisable(widget.type),
                        end: PaletteColors.navigationBarActive(widget.type),
                      ).animate(_animationController),
                      item: widget.item,
                    ),
                    const SizedBox(height: 6.0),
                    _NavigationBarLabel(
                      animation: TextStyleTween(
                        begin: TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.w600,
                          height: 12.0 / 10.0,
                          color: PaletteColors.navigationBarDisable(
                            widget.type,
                          ),
                        ),
                        end: TextStyle(
                          fontSize: 10.0,
                          fontWeight: FontWeight.w700,
                          height: 12.0 / 10.0,
                          color: PaletteColors.navigationBarActive(widget.type),
                        ),
                      ).animate(_animationController),
                      item: widget.item,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavigationBarIcon extends AnimatedWidget {
  final Animation<Color?> animation;
  final NavigationBarData item;
  final double size;

  const _NavigationBarIcon({
    required this.animation,
    required this.item,
    this.size = 24.0,
  }) : super(listenable: animation);

  Animation get _animation => listenable as Animation<Color?>;

  Widget _buildIconWidget() {
    if (item.icon is Image) {
      return Image(image: (item.icon as Image).image, color: _animation.value);
    }

    if (item.icon is Icon) {
      return Icon((item.icon as Icon).icon, color: _animation.value);
    }

    if (item.icon is String) {
      if ((item.icon as String).contains(ImageConstants.svgPrefix)) {
        return SvgPicture.asset(
          item.icon as String,
          colorFilter: ColorFilter.mode(_animation.value, BlendMode.srcIn),
        );
      } else {
        return Image.asset(item.icon as String, color: _animation.value);
      }
    }

    throw ArgumentError.value(
      item.icon,
      'icon',
      'Expected String, Icon or Image',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(dimension: size, child: _buildIconWidget());
  }
}

class _NavigationBarLabel extends AnimatedWidget {
  final Animation<TextStyle?> animation;
  final NavigationBarData item;

  const _NavigationBarLabel({required this.animation, required this.item})
    : super(listenable: animation);

  Animation get _animation => listenable as Animation<TextStyle?>;

  @override
  Widget build(BuildContext context) {
    return CustomText(text: item.label, style: _animation.value);
  }
}
