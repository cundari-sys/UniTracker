import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/UI/widgets/Sliders/CFU.dart';
import 'package:unitrack/UI/widgets/Sliders/Voto.dart';
import 'package:unitrack/model/Model.dart';
import 'package:unitrack/model/managers/shared_preferences/themeModeNotifier.dart';
import 'package:unitrack/model/objects/Simulazione.dart';

class VotoCFU extends ConsumerStatefulWidget {
  final void Function(SimulazioneEsito esito)? onSimula;

  const VotoCFU({super.key, this.onSimula});

  @override
  ConsumerState<VotoCFU> createState() => _VotoCFUState();
}

class _VotoCFUState extends ConsumerState<VotoCFU> {
  int _cfu = 9;
  int _voto = 27;
  bool _lode = false;

  void _avviaSimulazione() {
    final esito = Model.instance.calcolaSimulazioneEsame(_voto, _cfu, _lode);
    widget.onSimula?.call(esito);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final accent = isDark
        ? const Color.fromARGB(255, 255, 214, 49)
        : const Color.fromARGB(255, 23, 255, 186);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CfuSlider(
          initialCfu: _cfu,
          onChanged: (cfu) {
            setState(() => _cfu = cfu);
          },
        ),
        const SizedBox(height: 14),
        VotoSlider(
          initialVoto: _voto,
          initialLode: _lode,
          onChanged: (voto, lode) {
            setState(() {
              _voto = voto;
              _lode = lode;
            });
          },
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _avviaSimulazione,
            icon: const Icon(CupertinoIcons.wand_stars, size: 20),
            label: const Text(
              'Simula Esame',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
        ),
      ],
    );
  }
}