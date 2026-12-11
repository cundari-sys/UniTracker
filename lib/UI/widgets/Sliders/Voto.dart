import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/model/managers/shared_preferences/themeModeNotifier.dart';

class VotoSlider extends ConsumerStatefulWidget {
  final int initialVoto;
  final bool initialLode;
  final void Function(int voto, bool lode)? onChanged;

  const VotoSlider({
    super.key,
    this.initialVoto = 27,
    this.initialLode = false,
    this.onChanged,
  });

  @override
  ConsumerState<VotoSlider> createState() => _VotoSliderState();
}

class _VotoSliderState extends ConsumerState<VotoSlider> {
  late int _voto;
  late bool _lode;

  @override
  void initState() {
    super.initState();
    _voto = widget.initialVoto.clamp(18, 30);
    _lode = _voto == 30 && widget.initialLode;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final isLode = _voto == 30 && _lode;

    final primaryAccent = isDark
        ? const Color.fromARGB(255, 21, 160, 247)
        : const Color.fromARGB(255, 38, 255, 201);
    final accent = isLode ? const Color(0xFFFFB300) : primaryAccent;

    // Contrasto ad alta leggibilità per testo/icone in light mode sul verde menta
    final readableAccent = isLode
        ? (isDark ? const Color(0xFFFFB300) : const Color(0xFFB45309))
        : (isDark ? primaryAccent : const Color(0xFF065F46));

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
                  Icon(CupertinoIcons.rosette, size: 20, color: readableAccent),
                  const SizedBox(width: 8),
                  Text(
                    'Voto',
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
                  isLode ? '30L' : '$_voto',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: readableAccent,
                    letterSpacing: -0.4,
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
              value: _voto.toDouble(),
              min: 18,
              max: 30,
              divisions: 12,
              onChanged: (val) {
                setState(() {
                  _voto = val.round();
                  if (_voto < 30) _lode = false;
                });
                widget.onChanged?.call(_voto, _lode);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '18',
                  style: TextStyle(
                    fontSize: 12,
                    color: subTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '24',
                  style: TextStyle(
                    fontSize: 12,
                    color: subTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '30',
                  style: TextStyle(
                    fontSize: 12,
                    color: subTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: _voto == 30
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _lode
                            ? const Color(0xFFFFB300).withValues(alpha: 0.16)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.04)
                                : Colors.black.withValues(alpha: 0.03)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                CupertinoIcons.star_fill,
                                size: 17,
                                color: _lode
                                    ? (isDark ? const Color(0xFFFFB300) : const Color(0xFFB45309))
                                    : subTextColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Lode (+0.5 pt)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                            ],
                          ),
                          CupertinoSwitch(
                            value: _lode,
                            activeTrackColor: const Color(0xFFFFB300),
                            onChanged: (val) {
                              setState(() => _lode = val);
                              widget.onChanged?.call(_voto, _lode);
                            },
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}