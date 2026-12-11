import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/model/managers/shared_preferences/themeModeNotifier.dart';

class CfuSlider extends ConsumerStatefulWidget {
  final int initialCfu;
  final void Function(int cfu)? onChanged;

  const CfuSlider({
    super.key,
    this.initialCfu = 9,
    this.onChanged,
  });

  @override
  ConsumerState<CfuSlider> createState() => _CfuSliderState();
}

class _CfuSliderState extends ConsumerState<CfuSlider> {
  late int _cfu;
  static const List<int> _quickCfu = [3, 6, 9, 12];

  @override
  void initState() {
    super.initState();
    _cfu = widget.initialCfu.clamp(1, 18);
  }

  void _updateCfu(int newCfu) {
    setState(() => _cfu = newCfu);
    widget.onChanged?.call(_cfu);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final accent = isDark
        ? const Color.fromARGB(255, 10, 161, 236)
        : const Color.fromARGB(255, 38, 255, 201);

    // Testo e icone ad alto contrasto in light mode sul verde menta
    final readableAccent = isDark ? accent : const Color(0xFF065F46);

    final cardColor = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subTextColor = isDark ? Colors.white54 : Colors.black54;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(CupertinoIcons.book, size: 20, color: readableAccent),
                  const SizedBox(width: 8),
                  Text(
                    'Crediti (CFU)',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.16 : 0.24),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  '$_cfu CFU',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: readableAccent,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 5,
              activeTrackColor: accent,
              inactiveTrackColor: accent.withValues(alpha: isDark ? 0.18 : 0.25),
              thumbColor: Colors.white,
              overlayColor: accent.withValues(alpha: 0.18),
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 10,
                elevation: 2,
              ),
              tickMarkShape: SliderTickMarkShape.noTickMark,
              showValueIndicator: ShowValueIndicator.never,
            ),
            child: Slider(
              value: _cfu.toDouble(),
              min: 1,
              max: 18,
              divisions: 17,
              onChanged: (val) => _updateCfu(val.round()),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: _quickCfu.map((val) {
              final isSelected = _cfu == val;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: val == _quickCfu.last ? 0 : 8),
                  child: GestureDetector(
                    onTap: () => _updateCfu(val),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? accent
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.06)
                                : Colors.black.withValues(alpha: 0.04)),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        '$val',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? (isDark ? Colors.white : const Color(0xFF064E3B))
                              : subTextColor,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}