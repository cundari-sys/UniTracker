import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class EsameRecord {
  final int? id;
  final String nome;
  final int? voto;
  final int cfu;
  final bool lode;
  final DateTime? data;
  final int anno;
  final bool superato;

  const EsameRecord({
    this.id,
    required this.nome,
    this.voto,
    required this.cfu,
    required this.lode,
    this.data,
    required this.anno,
    required this.superato,
  });
}

class DatabaseManager {
  Database? _database;

  Future<void> _initDatabase() async {
    if (_database != null) return;

    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'unitrack.db');

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE esami (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT,
        voto INTEGER,
        cfu INTEGER,
        lode INTEGER,
        data INTEGER,
        deleted INTEGER,
        anno INTEGER,
        superato INTEGER
      )
    ''');
  }

  /// Database creati con la versione 1: aggiunge `anno` e `superato`.
  /// Per le righe gia' presenti usa la stessa stima che faceva l'app.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion >= 2) return;

    await db.execute('ALTER TABLE esami ADD COLUMN anno INTEGER');
    await db.execute('ALTER TABLE esami ADD COLUMN superato INTEGER');
    await db.execute('''
      UPDATE esami SET
        anno = CASE WHEN cfu >= 12 THEN 1 WHEN cfu >= 9 THEN 2 ELSE 3 END,
        superato = CASE WHEN voto >= 18 THEN 1 ELSE 0 END
    ''');
    // La versione 1 salvava 0 al posto di "nessun voto"
    await db.execute('UPDATE esami SET voto = NULL WHERE voto = 0');
  }

  Map<String, Object?> _toMap(EsameRecord esame) => {
        'nome': esame.nome,
        'voto': esame.voto,
        'cfu': esame.cfu,
        'lode': esame.lode ? 1 : 0,
        'data': esame.data?.millisecondsSinceEpoch,
        'anno': esame.anno,
        'superato': esame.superato ? 1 : 0,
      };

  /// Inserisce un nuovo esame e restituisce l'id assegnato dal database.
  Future<int> insertEsame(EsameRecord esame) async {
    await _initDatabase();
    return _database!.insert('esami', {..._toMap(esame), 'deleted': 0});
  }

  /// Aggiorna la riga esistente, senza crearne una nuova.
  Future<void> updateEsame(EsameRecord esame) async {
    await _initDatabase();
    await _database!.update(
      'esami',
      _toMap(esame),
      where: 'id = ?',
      whereArgs: [esame.id],
    );
  }

  Future<List<EsameRecord>> getAllEsami() async {
    await _initDatabase();
    var db = _database;
    if (db == null) return [];

    var queryResult = await db.rawQuery(
      'SELECT * FROM esami WHERE deleted = 0 ORDER BY data DESC',
    );

    if (queryResult.isEmpty) return [];

    List<EsameRecord> esami = [];
    for (var current in queryResult) {
      esami.add(
        EsameRecord(
          id: current['id'] as int,
          nome: current['nome'] as String,
          voto: current['voto'] as int?,
          cfu: current['cfu'] as int,
          lode: (current['lode'] as int) == 1,
          data: current['data'] == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(current['data'] as int),
          anno: current['anno'] as int,
          superato: (current['superato'] as int) == 1,
        ),
      );
    }
    return esami;
  }

  Future<int> countEsami() async {
    await _initDatabase();
    var db = _database;
    if (db == null) return 0;

    return Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM esami WHERE deleted = 0',
          ),
        ) ??
        0;
  }

  Future<void> deleteEsame(int id) async {
    await _initDatabase();
    await _database?.update(
      'esami',
      {'deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}