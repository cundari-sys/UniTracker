import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/UI/widgets/Raccolta/Voto-CFU.dart';
import 'package:unitrack/model/Model.dart';
import 'package:unitrack/model/managers/shared_preferences/themeModeNotifier.dart';
import 'package:unitrack/model/objects/Simulazione.dart';

class Simulazione extends ConsumerStatefulWidget {
  const Simulazione({super.key});

  @override
  ConsumerState<Simulazione> createState() => _SimulazioneState();
}

class _SimulazioneState extends ConsumerState<Simulazione> {
  SimulazioneEsito? _esito;
  int _votoLaureaTarget = 110;
  int _simRunId = 0; // Forza il riavvio dell'animazione da 0 ad ogni simulazione

  /// Colore in base alle soglie della media richiesta per il target:
  /// - Verde <= 27
  /// - Arancione tra 27 e 29.5
  /// - Rosso > 29.5 / > 30
  Color _targetMediaColor(double mediaRichiesta) {
    if (mediaRichiesta <= 27.0) return const Color(0xFF10B981); // Verde
    if (mediaRichiesta <= 29.5) return const Color(0xFFF59E0B); // Arancione
    return const Color(0xFFEF4444); // Rosso
  }

  /// Colore dinamico in base alla media simulata ottenuta
  Color _mediaOttenutaColor(double mediaOttenuta) {
    if (mediaOttenuta >= 27.0) return const Color(0xFF10B981); // Verde
    if (mediaOttenuta >= 24.0) return const Color(0xFFF59E0B); // Arancione
    return const Color(0xFFEF4444); // Rosso
  }

  Color _deltaColor(double delta) {
    if (delta > 0.005) return const Color(0xFF10B981);
    if (delta < -0.005) return const Color(0xFFEF4444);
    return const Color(0xFF3B82F6);
  }

  String _formatDelta(double delta, {int decimals = 2}) {
    final sign = delta > 0.005 ? '+' : '';
    return '$sign${delta.toStringAsFixed(decimals)}';
  }

  /// Calcola la media necessaria sui CFU rimanenti per raggiungere `_votoLaureaTarget`
  double _calcolaMediaRichiesta({
    required double mediaAttuale,
    required int cfuAcquisiti,
    required int cfuTotaliCorso,
    required int targetLaurea,
  }) {
    final int cfuRimanenti = cfuTotaliCorso - cfuAcquisiti;
    final double mediaTarget = (targetLaurea * 3.0) / 11.0;

    if (cfuRimanenti <= 0) return mediaAttuale;

    final double puntiNecessari =
        (mediaTarget * cfuTotaliCorso) - (mediaAttuale * cfuAcquisiti);
    final double mediaRichiesta = puntiNecessari / cfuRimanenti;
    return mediaRichiesta < 18.0 ? 18.0 : mediaRichiesta;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final model = ref.watch(modelProvider);
    final colorScheme = Theme.of(context).colorScheme;

    final cardColor = isDark ? const Color(0xFF1C1C1E) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final subTextColor = isDark ? Colors.white54 : Colors.black54;

    const int maxCfu = 180;

    // Se è attiva una simulazione, calcola la media richiesta partendo dai nuovi CFU/media simulati
    final double mediaBase = _esito?.mediaPonderata ?? model.mediaPonderata;
    final int cfuBase = _esito?.cfuTotali ?? model.cfuTotali;

    final double mediaRichiesta = _calcolaMediaRichiesta(
      mediaAttuale: mediaBase,
      cfuAcquisiti: cfuBase,
      cfuTotaliCorso: maxCfu,
      targetLaurea: _votoLaureaTarget,
    );

    final Color targetColor = _targetMediaColor(mediaRichiesta);
    final double targetProgress = (mediaRichiesta / 30.0).clamp(0.0, 1.0);
    final bool irraggiungibile = mediaRichiesta > 30.0;

    // Dati per l'indicatore circolare della media simulata ottenuta
    final Color resultColor = _esito != null
        ? _mediaOttenutaColor(_esito!.mediaPonderata)
        : const Color(0xFF3B82F6);
    final double resultProgress = _esito != null
        ? (_esito!.mediaPonderata / 30.0).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Builder(
          builder: (context) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Row(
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
                    Icons.science_rounded,
                    size: 20,
                    color: isDark ? const Color(0xFF38E0FF) : const Color(0xFF0099CC),
                  ),
                ),
                const SizedBox(width: 11),
                Text(
                  'Simulazione',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: isDark ? const Color(0xFFF3F6FA) : const Color(0xFF11151C),
                  ),
                ),
              ],
            );
          },
        ),
        centerTitle: false,
        titleSpacing: 16,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. IN ALTO: Indicatore Circolare Media Richiesta per il Voto Target
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(
                        targetColor.withValues(alpha: isDark ? 0.08 : 0.04),
                        cardColor,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: targetColor.withValues(alpha: 0.4),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  CupertinoIcons.flag_fill,
                                  size: 18,
                                  color: targetColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Obiettivo Laurea',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                            // Controllo rapido Voto di Laurea Target (90 -> 110)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : Colors.black.withValues(alpha: 0.04),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: _votoLaureaTarget > 90
                                        ? () => setState(
                                            () => _votoLaureaTarget -= 1)
                                        : null,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      child: Icon(
                                        CupertinoIcons.minus,
                                        size: 15,
                                        color: _votoLaureaTarget > 90
                                            ? textColor
                                            : subTextColor,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6),
                                    child: Text(
                                      '$_votoLaureaTarget / 110',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: targetColor,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _votoLaureaTarget < 110
                                        ? () => setState(
                                            () => _votoLaureaTarget += 1)
                                        : null,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      child: Icon(
                                        CupertinoIcons.plus,
                                        size: 15,
                                        color: _votoLaureaTarget < 110
                                            ? textColor
                                            : subTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Indicatore circolare animato da 0 alla media richiesta
                        SizedBox(
                          width: 104,
                          height: 104,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0.0,
                              end: targetProgress,
                            ),
                            duration: const Duration(milliseconds: 1100),
                            curve: Curves.easeInOutCubic,
                            builder: (context, value, _) {
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox.expand(
                                    child: CircularProgressIndicator(
                                      value: value,
                                      strokeWidth: 9,
                                      backgroundColor: colorScheme.onSurface
                                          .withValues(alpha: 0.1),
                                      color: targetColor,
                                      strokeCap: StrokeCap.round,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            irraggiungibile
                                                ? '> 30'
                                                : mediaRichiesta
                                                    .toStringAsFixed(2),
                                            maxLines: 1,
                                            softWrap: false,
                                            style: TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.w800,
                                              color: targetColor,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                          Text(
                                            'media req.',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: subTextColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 12),
                        Text(
                          irraggiungibile
                              ? 'Con i CFU rimanenti (${maxCfu - cfuBase}) serve una media superiore a 30'
                              : 'Media necessaria sui ${maxCfu - cfuBase} CFU rimanenti per $_votoLaureaTarget',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: subTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. SUBITO SOTTO: Form per inserire CFU e Voto dell'esame
                  VotoCFU(
                    onSimula: (esito) {
                      setState(() {
                        _esito = esito;
                        _simRunId++;
                      });
                    },
                  ),

                  // 3. RISULTATO SIMULAZIONE: Indicatore Circolare Media animato da 0
                  AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: _esito == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Color.alphaBlend(
                                  resultColor.withValues(
                                    alpha: isDark ? 0.10 : 0.06,
                                  ),
                                  cardColor,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: resultColor.withValues(alpha: 0.55),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: resultColor.withValues(
                                      alpha: isDark ? 0.18 : 0.12,
                                    ),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        CupertinoIcons.sparkles,
                                        size: 18,
                                        color: resultColor,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Media Simulata Ottenuta',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: subTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // Indicatore Circolare Media: parte da 0.0 fino al valore ottenuto
                                  SizedBox(
                                    key: ValueKey(_simRunId),
                                    width: 104,
                                    height: 104,
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween<double>(
                                        begin: 0.0,
                                        end: resultProgress,
                                      ),
                                      duration:
                                          const Duration(milliseconds: 1200),
                                      curve: Curves.easeInOutCubic,
                                      builder: (context, value, _) {
                                        final animatedMedia = value * 30.0;
                                        return Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            SizedBox.expand(
                                              child: CircularProgressIndicator(
                                                value: value,
                                                strokeWidth: 9,
                                                backgroundColor: colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.1),
                                                color: resultColor,
                                                strokeCap: StrokeCap.round,
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(10),
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      animatedMedia
                                                          .toStringAsFixed(2),
                                                      maxLines: 1,
                                                      softWrap: false,
                                                      style: TextStyle(
                                                        fontSize: 24,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: colorScheme
                                                            .onSurface,
                                                      ),
                                                    ),
                                                    Text(
                                                      _formatDelta(
                                                          _esito!.deltaMedia),
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: _deltaColor(
                                                            _esito!.deltaMedia),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),

                                  const SizedBox(height: 18),
                                  Divider(height: 1, color: borderColor),
                                  const SizedBox(height: 16),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MetricTile(
                                          label: 'Proiezione',
                                          value: _esito!.proiezioneLaurea
                                              .toStringAsFixed(1),
                                          badgeText: _formatDelta(
                                            _esito!.deltaProiezione,
                                            decimals: 1,
                                          ),
                                          badgeColor: _deltaColor(
                                              _esito!.deltaProiezione),
                                          textColor: textColor,
                                          subTextColor: subTextColor,
                                        ),
                                      ),
                                      Container(
                                        width: 1,
                                        height: 56,
                                        color: borderColor,
                                      ),
                                      Expanded(
                                        child: _MetricTile(
                                          label: 'CFU Totali',
                                          value: '${_esito!.cfuTotali}',
                                          badgeText:
                                              '+${_esito!.cfuTotali - model.cfuTotali} CFU',
                                          badgeColor: const Color(0xFF3B82F6),
                                          textColor: textColor,
                                          subTextColor: subTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String badgeText;
  final Color badgeColor;
  final Color textColor;
  final Color subTextColor;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.badgeText,
    required this.badgeColor,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: subTextColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            badgeText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: badgeColor,
            ),
          ),
        ),
      ],
    );
  }
}