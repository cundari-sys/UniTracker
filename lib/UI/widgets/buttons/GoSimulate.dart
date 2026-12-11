import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/model/managers/shared_preferences/themeModeNotifier.dart';
import 'package:unitrack/model/Model.dart';

class GoSimulate extends ConsumerWidget {
  final VoidCallback? onPressed;
  final int simulazioneTabIndex;

  const GoSimulate({
    super.key,
    this.onPressed,
    this.simulazioneTabIndex = 2, // Indice della tab Simulazione nella barra a onde
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(themeModeProvider);
    final isSession = ref.watch(modelProvider).isSession;

    final baseColor = currentThemeMode == ThemeMode.dark
        ? const Color(0xFFD500F9)
        : const Color(0xFF651FFF);

    final effectiveColor =
        isSession ? baseColor : baseColor.withValues(alpha: 0.45);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 220,
          maxWidth: 360,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            boxShadow: isSession
                ? [
                    BoxShadow(
                      color: baseColor.withValues(alpha: 0.48),
                      blurRadius: 12,
                      spreadRadius: 1,
                      offset: Offset.zero,
                    ),
                    BoxShadow(
                      color: baseColor.withValues(alpha: 0.78),
                      blurRadius: 32,
                      spreadRadius: 4,
                      offset: Offset.zero,
                    ),
                  ]
                : const [],
          ),
          child: ElevatedButton.icon(
            onPressed: onPressed ??
                () {
                  ref.read(navIndexProvider.notifier).state = simulazioneTabIndex;
                },
            icon: const Icon(CupertinoIcons.wand_stars, size: 22),
            label: const Text(
              'Simula',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: effectiveColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: baseColor.withValues(alpha: 0.35),
              disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
              minimumSize: const Size(220, 60),
              elevation: 0,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
        ),
      ),
    );
  }
}