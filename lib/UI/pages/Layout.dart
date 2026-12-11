import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:curved_navigation_bar_pro/curved_navigation_bar_pro.dart';
import 'package:unitrack/UI/pages/Simulazione.dart';
import 'package:unitrack/model/Model.dart';
import 'Home.dart';
import 'Esami.dart';

class Layout extends ConsumerStatefulWidget {
  const Layout({super.key});

  @override
  ConsumerState<Layout> createState() => _LayoutState();
}

class _LayoutState extends ConsumerState<Layout> {
  final PageController _pageController = PageController(initialPage: 1);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (_pageController.hasClients && _pageController.page?.round() != index) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(navIndexProvider);

    // Quando GoSimulate (o qualsiasi altro widget) cambia navIndexProvider, anima la PageView
    ref.listen<int>(navIndexProvider, (previous, next) {
      _goToPage(next);
    });

    final List<Widget> bottomBarPages = const [
      Esami(),
      Home(), // Indice 1
      Simulazione(), // Indice 2
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(),
        onPageChanged: (index) {
          if (ref.read(navIndexProvider) != index) {
            ref.read(navIndexProvider.notifier).state = index;
          }
        },
        children: bottomBarPages,
      ),
      bottomNavigationBar: CurvedNavigationBarPro(
        currentIndex: currentIndex,
        navbarStyle: CNBPStyles.deepSpaceDark,
        backgroundColor: Colors.transparent,
        inactiveColor: Colors.white,
        elevation: 22,
        shadowColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF00E5FF).withValues(alpha: 0.2)
            : Colors.black38,
        items: const [
          CurvedNavigationItemPro(
            inactiveIcon: Icons.list_alt_rounded,
            activeIcon: Icons.list_alt_rounded,
            label: 'Esami',
          ),
          CurvedNavigationItemPro(
            inactiveIcon: CupertinoIcons.house,
            activeIcon: CupertinoIcons.house_fill,
            label: 'Home',
          ),
          CurvedNavigationItemPro(
            inactiveIcon: Icons.science_outlined,
            activeIcon: Icons.science,
            label: 'Simulazione',
          ),
        ],
        onTap: (i) {
          ref.read(navIndexProvider.notifier).state = i;
          _goToPage(i);
        },
      ),
    );
  }
}