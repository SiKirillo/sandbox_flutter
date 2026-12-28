part of '../../demo.dart';

/// Tab shell. Mirrors the seller app: one indexed stack, the bar over the body.
class HomeBuilder extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const HomeBuilder({super.key, required this.navigationShell});

  void _onSelect(int index) {
    navigationShell.goBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: locator<LocaleProvider>(),
      builder: (context, _) {
        return PopScope(
          canPop: navigationShell.currentIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && navigationShell.currentIndex != 0) {
              _onSelect(0);
            }
          },
          child: Scaffold(
            backgroundColor: PaletteColors.scaffold(),
            body: ColoredBox(
              color: PaletteColors.scaffold(),
              child: Stack(
                children: [
                  navigationShell,
                  Positioned(
                    left: 0.0,
                    right: 0.0,
                    bottom: 0.0,
                    child: CustomNavigationBar(
                      currentIndex: navigationShell.currentIndex,
                      onSelect: _onSelect,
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
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
