import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:unitrack/model/managers/database/db_helper.dart';
import 'package:unitrack/model/objects/Simulazione.dart';
import 'package:unitrack/model/objects/exam.dart';
import 'package:unitrack/model/utility/AcademicCalculator.dart';
import 'utility/cfu_media_proiezione.dart';
import 'package:unitrack/model/managers/shared_preferences/UserName.dart';
import 'package:unitrack/model/Context/light.dart';

class Model extends ChangeNotifier {
  static final Model _instance = Model._internal();
  factory Model() => _instance;
  Model._internal() {
    caricaNome();
    caricaEsami();
  }
  static Model get instance => _instance;

  final DatabaseManager _dbManager = DatabaseManager();

  String? _name;

  String? get nomestudente => _name;
  bool get isNameEmpty => _name == null || _name!.isEmpty;

  final List<Exam> _esami = [];

  List<Exam> get esami => _esami;

  List<Exam> get esamiPrimoAnno => _esami.where((e) => e.anno == 1).toList();
  List<Exam> get esamiSecondoAnno => _esami.where((e) => e.anno == 2).toList();
  List<Exam> get esamiTerzoAnno => _esami.where((e) => e.anno == 3).toList();

  List<Exam> esamiPerAnno(int anno) {
    if (anno == 0) return esami;
    return _esami.where((e) => e.anno == anno).toList();
  }

  Future<void> caricaNome() async {
    _name = await Username.instance.getNome();
    notifyListeners();
  }

  Future<void> setNome(String value) async {
    if (value.isNotEmpty) {
      await Username.instance.setNome(value);
      await caricaNome();
    }
  }

  Future<void> caricaEsami() async {
    try {
      final records = await _dbManager.getAllEsami();
      _esami
        ..clear()
        ..addAll(records.map(_fromRecord));
      notifyListeners();
    } catch (_) {
      // Mantiene la lista corrente se il DB non è ancora pronto
    }
  }

  int get cfuTotali {
    return AcademicCalculator.calcolaCfuTotali(_esami);
  }

  double get mediaPonderata {
    return AcademicCalculator.calcolaMediaPonderata(_esami);
  }

  double getProiezioneLaurea() {
    return AcademicCalculator.calcolaProiezione(_esami);
  }

  Future<void> eliminaEsame(String id) async {
    _esami.removeWhere((e) => e.id == id);
    notifyListeners();
    final numericId = int.tryParse(id);
    if (numericId != null) {
      await _dbManager.deleteEsame(numericId);
    }
  }

  Future<void> modificaEsame(Exam esameModificato) async {
    final index = _esami.indexWhere((e) => e.id == esameModificato.id);
    if (index != -1) {
      _esami[index] = esameModificato;
      notifyListeners();
      await _dbManager.updateEsame(_toRecord(esameModificato));
    }
  }

  Future<void> aggiungiEsame(Exam esame) async {
    // Prima si salva, cosi' in memoria resta lo stesso id del database
    final id = await _dbManager.insertEsame(_toRecord(esame));
    _esami.add(
      Exam(
        id: id.toString(),
        nome: esame.nome,
        cfu: esame.cfu,
        anno: esame.anno,
        voto: esame.voto,
        lode: esame.lode,
        superato: esame.superato,
        data: esame.data,
      ),
    );
    notifyListeners();
  }

  Exam? getEsame(String key) {
    final index = _esami.indexWhere((e) => e.id == key);
    if (index != -1) {
      return _esami[index];
    }
    return null;
  }

  DateTime? parseData(String raw) {
    final testo = raw.trim();
    if (testo.isEmpty) return null;

    // Supporta formato gg/mm/aaaa
    final partiSlash = testo.split('/');
    if (partiSlash.length == 3) {
      final g = int.tryParse(partiSlash[0]);
      final m = int.tryParse(partiSlash[1]);
      final a = int.tryParse(partiSlash[2]);
      if (g != null && m != null && a != null) {
        final data = DateTime(a, m, g);
        // DateTime accetta 31/02 e lo sposta a marzo: qui si rifiuta
        return data.day == g && data.month == m ? data : null;
      }
    }

    // Fallback per formato ISO (es. 2026-11-21)
    return DateTime.tryParse(testo);
  }

  bool get isSession => Light.instance.isSession;

  SimulazioneEsito calcolaSimulazioneEsame(int voto, int cfu, bool lode) {
    final esameSimulato = Exam(
      id: 'simulated_exam',
      nome: 'Esame simulato',
      cfu: cfu,
      voto: voto,
      lode: voto == 30 && lode,
      superato: true,
      anno: 3,
    );

    return AcademicCalculatorSim.simulazione(
      esameSimulato,
      esami,
      mediaPonderata,
      getProiezioneLaurea(),
    );
  }

  EsameRecord _toRecord(Exam esame) {
    return EsameRecord(
      id: int.tryParse(esame.id),
      nome: esame.nome,
      voto: esame.voto,
      cfu: esame.cfu,
      lode: esame.lode ?? false,
      data: esame.data,
      anno: esame.anno,
      superato: esame.superato,
    );
  }

  Exam _fromRecord(EsameRecord record) {
    return Exam(
      id: record.id.toString(),
      nome: record.nome,
      cfu: record.cfu,
      voto: record.voto,
      data: record.data,
      superato: record.superato,
      lode: record.lode,
      anno: record.anno,
    );
  }
}

final modelProvider = ChangeNotifierProvider<Model>((ref) {
  return Model.instance;
});

final navIndexProvider = StateProvider<int>((ref) => 1);