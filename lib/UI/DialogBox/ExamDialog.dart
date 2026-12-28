import 'dart:ui';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/UI/Theme/TextField/TexFieldStyle.dart';
import 'package:unitrack/model/Model.dart';
import 'package:unitrack/model/objects/exam.dart';

class Examdialog extends ConsumerStatefulWidget {
  final String? id;
  const Examdialog({super.key, this.id});

  @override
  ConsumerState<Examdialog> createState() => _ExamState();
}

class _ExamState extends ConsumerState<Examdialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _voto = TextEditingController();
  final TextEditingController _cfu = TextEditingController();
  final TextEditingController _data = TextEditingController();
  final TextEditingController _anno = TextEditingController();

  bool _superato = false;
  bool _lode = false;
  bool _initialized = false;

  bool get isEditing => widget.id != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized && isEditing) {
      final exam = ref.read(modelProvider).getEsame(widget.id!);
      if (exam != null) {
        _name.text = exam.nome;
        _cfu.text = exam.cfu.toString();
        _anno.text = exam.anno.toString();
        _voto.text = exam.voto?.toString() ?? '';
        _superato = exam.superato;
        _lode = exam.lode ?? false;

        final dataExam = exam.data;
        if (dataExam != null) {
          final giorno = dataExam.day.toString().padLeft(2, '0');
          final mese = dataExam.month.toString().padLeft(2, '0');
          final annoData = dataExam.year.toString();
          _data.text = '$giorno/$mese/$annoData';
        } else {
          _data.text = '';
        }
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _voto.dispose();
    _cfu.dispose();
    _data.dispose();
    _anno.dispose();
    super.dispose();
  }

  void _salva() {
    final nome = _name.text.trim();
    final cfu = int.tryParse(_cfu.text.trim());
    final anno = int.tryParse(_anno.text.trim());
    final voto = _superato ? int.tryParse(_voto.text.trim()) : null;
    final lode = (_superato && voto == 30) ? _lode : false;

    final DateTime? data = ref.read(modelProvider).parseData(_data.text);

    String? errore;
    if (nome.isEmpty) {
      errore = 'Inserisci il nome dell\'esame';
    } else if (cfu == null || cfu < 1 || cfu > 30) {
      errore = 'Inserisci i CFU, tra 1 e 30';
    } else if (anno == null || anno < 1 || anno > 3) {
      errore = 'Inserisci un anno tra 1 e 3';
    } else if (_superato && (voto == null || voto < 18 || voto > 30)) {
      errore = 'Inserisci un voto tra 18 e 30';
    } else if (_data.text.trim().isNotEmpty && data == null) {
      errore = 'Data non valida: usa gg/mm/aaaa';
    }

    if (errore != null) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(content: Text(errore!)),
      );
      return;
    }

    final examDaSalvare = Exam(
      id: isEditing ? widget.id! : DateTime.now().millisecondsSinceEpoch.toString(),
      nome: nome,
      cfu: cfu!,
      anno: anno!,
      voto: voto,
      lode: lode,
      superato: _superato,
      data: data,
    );

    if (isEditing) {
      ref.read(modelProvider).modificaEsame(examDaSalvare);
    } else {
      ref.read(modelProvider).aggiungiEsame(examDaSalvare);
    }

    Navigator.of(context).pop();
  }

  Widget _buildSwitchTile({
    required bool isDarkMode,
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    final enabled = onChanged != null;
    final cardFill = isDarkMode
        ? Colors.white.withValues(alpha: enabled ? 0.05 : 0.02)
        : Colors.black.withValues(alpha: enabled ? 0.03 : 0.015);
    final borderCol = isDarkMode
        ? Colors.white.withValues(alpha: enabled ? 0.08 : 0.04)
        : Colors.black.withValues(alpha: enabled ? 0.06 : 0.03);

    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: cardFill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderCol),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 19,
              color: isDarkMode ? const Color(0xFF38E0FF) : const Color(0xFF0099FF),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            Switch.adaptive(
              value: value,
              activeTrackColor: const Color(0xFF00B8FF),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.black.withValues(alpha: isDarkMode ? 0.45 : 0.30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: GestureDetector(
                onTap: () {}, // impedisce la chiusura cliccando dentro la card
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 410),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xF0181C24)
                          : const Color(0xF5FFFFFF),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isDarkMode
                            ? const Color(0xFF00D2FF).withValues(alpha: 0.22)
                            : const Color(0xFF00D2FF).withValues(alpha: 0.25),
                        width: 1.1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDarkMode ? 0.5 : 0.16),
                          blurRadius: 40,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isDarkMode
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : Colors.black.withValues(alpha: 0.05),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                CupertinoIcons.xmark,
                                size: 15,
                                color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0072FF).withValues(alpha: 0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Icon(
                            isEditing
                                ? CupertinoIcons.pencil
                                : CupertinoIcons.doc_text_fill,
                            size: 30,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          isEditing ? "Modifica Esame" : "Nuovo Esame",
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isEditing
                              ? "Aggiorna i dettagli dell'esame"
                              : "Inserisci i dati del tuo esame",
                          style: TextStyle(
                            fontSize: 13.5,
                            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 20),

                        UniTextField(
                          controller: _name,
                          labelTesto: 'Nome esame',
                          hintText: "es. Basi di Dati",
                          icona: CupertinoIcons.book,
                          width: double.infinity,
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: UniTextField(
                                controller: _cfu,
                                labelTesto: 'CFU',
                                hintText: "es. 9",
                                icona: CupertinoIcons.number,
                                width: double.infinity,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: UniTextField(
                                controller: _anno,
                                labelTesto: 'Anno',
                                hintText: "1, 2 o 3",
                                icona: CupertinoIcons.calendar,
                                width: double.infinity,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: UniTextField(
                                controller: _voto,
                                labelTesto: 'Voto',
                                hintText: "18 - 30",
                                icona: CupertinoIcons.star,
                                width: double.infinity,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 6,
                              child: UniTextField(
                                controller: _data,
                                labelTesto: 'Data',
                                hintText: "gg/mm/aaaa",
                                icona: CupertinoIcons.time,
                                width: double.infinity,
                              ),
                            ),
                          ],
                        ),

                        _buildSwitchTile(
                          isDarkMode: isDarkMode,
                          icon: CupertinoIcons.checkmark_alt_circle,
                          title: "Esame superato",
                          value: _superato,
                          onChanged: (val) => setState(() {
                            _superato = val;
                            if (!val) _lode = false;
                          }),
                        ),
                        _buildSwitchTile(
                          isDarkMode: isDarkMode,
                          icon: CupertinoIcons.sparkles,
                          title: "Lode",
                          value: _lode,
                          onChanged: _superato
                              ? (val) => setState(() => _lode = val)
                              : null,
                        ),

                        const SizedBox(height: 20),

                        Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0072FF).withValues(alpha: 0.32),
                                blurRadius: 16,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _salva,
                            child: Text(
                              isEditing ? "Salva modifiche" : "Aggiungi esame",
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.2,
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
          ),
        ),
      ),
    );
  }
}