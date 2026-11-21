import 'package:material_ui/material_ui.dart';
import 'package:unitrack/UI/widgets/ListView/exam_list.dart';

class EsamiTabBar extends StatelessWidget implements PreferredSizeWidget {
  const EsamiTabBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final titleColor = isDark ? const Color(0xFFF3F6FA) : const Color(0xFF11151C);
    final iconColor = isDark ? const Color(0xFF38E0FF) : const Color(0xFF0099CC);
    final trackColor = isDark ? const Color(0xFF141B24) : const Color(0xFFF3F7FA);
    final unselectedTextColor = isDark ? const Color(0xFF8E9BB0) : const Color(0xFF5A6577);
    final trackShadowColor = isDark
        ? Colors.black.withValues(alpha: 0.35)
        : Colors.black.withValues(alpha: 0.05);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleSpacing: 16,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF00D2FF).withValues(alpha: isDark ? 0.28 : 0.24),
                      const Color(0xFF0088FF).withValues(alpha: isDark ? 0.14 : 0.10),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF00D2FF).withValues(alpha: isDark ? 0.55 : 0.45),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00B8FF).withValues(alpha: isDark ? 0.24 : 0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 20,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 11),
              Text(
                'Esami',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: titleColor,
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFF00D2FF).withValues(alpha: isDark ? 0.36 : 0.32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: trackShadowColor,
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  splashBorderRadius: BorderRadius.circular(18.5),
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  labelColor: Colors.white,
                  unselectedLabelColor: unselectedTextColor,
                  labelStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                  ),
                  indicator: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF00D2FF),
                        Color(0xFF0088FF),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18.5),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: isDark ? 0.25 : 0.35),
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00A8FF).withValues(alpha: isDark ? 0.45 : 0.36),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  tabs: const [
                    Tab(text: '1° Anno'),
                    Tab(text: '2° Anno'),
                    Tab(text: '3° Anno'),
                    Tab(text: 'Tutti'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [
            ExamList(anno: 1),
            ExamList(anno: 2),
            ExamList(anno: 3),
            ExamList(anno: 0),
          ],
        ),
      ),
    );
  }
}