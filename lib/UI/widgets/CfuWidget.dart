import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/model/Model.dart';
import 'package:unitrack/model/utility/constants.dart';

class CfuCard extends ConsumerWidget {
  const CfuCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(modelProvider);
    final double targetValue = Constants.maxCfu > 0
        ? (model.cfuTotali / Constants.maxCfu).clamp(0.0, 1.0)
        : 0.0;

    final colorScheme = Theme.of(context).colorScheme;
    const accentColor = Color(0xFF00E5FF);

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 460;

            final progressSection = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'CFU Ottenuti',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.65),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 92,
                  height: 92,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: targetValue),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeInOutCubic,
                    builder: (context, value, _) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 9,
                              backgroundColor:
                                  colorScheme.onSurface.withValues(alpha: 0.1),
                              color: accentColor,
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                model.cfuTotali.toString(),
                                maxLines: 1,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );

            final metricsRow = Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    context,
                    title: 'CFU',
                    value: '${model.cfuTotali}/${Constants.maxCfu}',
                    icon: Icons.school_outlined,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricItem(
                    context,
                    title: 'Media',
                    value: model.mediaPonderata.toStringAsFixed(2),
                    icon: Icons.star_outline_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricItem(
                    context,
                    title: 'Proiezione',
                    value: model.getProiezioneLaurea().toStringAsFixed(2),
                    icon: Icons.trending_up_rounded,
                  ),
                ),
              ],
            );

            if (isCompact) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  progressSection,
                  const SizedBox(height: 20),
                  metricsRow,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                progressSection,
                const SizedBox(width: 28),
                Expanded(child: metricsRow),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMetricItem(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    const accentColor = Color(0xFF00E5FF);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 22,
          color: accentColor.withValues(alpha: 0.85),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}