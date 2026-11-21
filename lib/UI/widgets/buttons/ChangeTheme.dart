import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/model/managers/shared_preferences/themeModeNotifier.dart';

class Changetheme extends ConsumerWidget {
  const Changetheme({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode currentThemeMode = ref.watch(themeModeProvider);
    final isDark = currentThemeMode == ThemeMode.dark;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 220,
          maxWidth: 360,
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            ref.read(themeModeProvider.notifier).toggleTheme();
          },
          icon: Icon(
            isDark ? Icons.light_mode : Icons.dark_mode,
            size: 22,
          ),
          label: Text(
            isDark ? 'Modalità Chiara' : 'Modalità Scura',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            minimumSize: const Size(220, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),
      ),
    );
  }
}