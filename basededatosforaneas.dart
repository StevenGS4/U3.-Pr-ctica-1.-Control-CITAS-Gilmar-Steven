import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'persona.dart';
import 'cita.dart';

class DB {
  static const _dbName = "ejercicio2.db";
  static const _dbVersion = 1;

  static Future<Database> _conectarDB() async {
    return openDatabase(
      join(await getDatabasesPath(), _dbName),
      version: _dbVersion,
      onConfigure: (db) async {
        // Activar llaves foráneas (nota: 'foreign_keys' en plural)
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE PERSONA(
            IDPERSONA INTEGER PRIMARY KEY AUTOINCREMENT,
            NOMBRE TEXT NOT NULL,
            TELEFONO TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE CITA(
            IDCITA INTEGER PRIMARY KEY AUTOINCREMENT,
            LUGAR TEXT,
            FECHA TEXT,
            HORA TEXT,
            ANOTACIONES TEXT,
            IDPERSONA INTEGER NOT NULL,
            FOREIGN KEY (IDPERSONA)
              REFERENCES PERSONA(IDPERSONA)
              ON DELETE CASCADE
              ON UPDATE CASCADE
          )
        ''');
      },
    );
  }

  // ----------------- PERSONA CRUD -----------------
  static Future<int> insertarPersona(Persona p) async {
    final db = await _conectarDB();
    return db.insert('PERSONA', p.toJSON()..remove('IDPERSONA'));
  }

  static Future<List<Persona>> obtenerPersonas() async {
    final db = await _conectarDB();
    final res = await db.query('PERSONA', orderBy: 'NOMBRE ASC');
    return res.map((e) => Persona.fromMap(e)).toList();
  }

  static Future<int> actualizarPersona(Persona p) async {
    final db = await _conectarDB();
    return db.update(
      'PERSONA',
      p.toJSON()..remove('IDPERSONA'),
      where: 'IDPERSONA = ?',
      whereArgs: [p.idPersona],
    );
  }

  static Future<int> eliminarPersona(int idPersona) async {
    final db = await _conectarDB();
    return db.delete('PERSONA', where: 'IDPERSONA = ?', whereArgs: [idPersona]);
  }

  // ----------------- CITA CRUD -----------------
  static Future<int> insertarCita(Cita c) async {
    final db = await _conectarDB();
    return db.insert('CITA', c.toJSON()..remove('IDCITA'));
  }

  static Future<List<Cita>> obtenerCitas() async {
    final db = await _conectarDB();
    final res = await db.query(
      'CITA',
      orderBy: 'FECHA ASC, HORA ASC',
    );
    return res.map((e) => Cita.fromMap(e)).toList();
  }

  static Future<List<Cita>> obtenerCitasPorPersona(int idPersona) async {
    final db = await _conectarDB();
    final res = await db.query(
      'CITA',
      where: 'IDPERSONA = ?',
      whereArgs: [idPersona],
      orderBy: 'FECHA ASC, HORA ASC',
    );
    return res.map((e) => Cita.fromMap(e)).toList();
  }

  static Future<int> actualizarCita(Cita c) async {
    final db = await _conectarDB();
    return db.update(
      'CITA',
      c.toJSON()..remove('IDCITA'),
      where: 'IDCITA = ?',
      whereArgs: [c.idCita],
    );
  }

  static Future<int> eliminarCita(int idCita) async {
    final db = await _conectarDB();
    return db.delete('CITA', where: 'IDCITA = ?', whereArgs: [idCita]);
  }

  // ----------- VISTA HOY Y POSTERIORES -----------
  /// FECHA guardada como 'YYYY-MM-DD'
  static Future<List<Cita>> obtenerCitasHoyYPosteriores(String hoyISO) async {
    final db = await _conectarDB();
    final res = await db.query(
      'CITA',
      where: 'FECHA >= ?',
      whereArgs: [hoyISO],
      orderBy: 'FECHA ASC, HORA ASC',
    );
    return res.map((e) => Cita.fromMap(e)).toList();
  }

  // ----------- JOIN para mostrar nombre de persona -----------
  static Future<List<Map<String, dynamic>>> obtenerCitasConPersonaHoy(String hoyISO) async {
    final db = await _conectarDB();
    return db.rawQuery('''
    SELECT C.IDCITA, C.LUGAR, C.FECHA, C.HORA, C.ANOTACIONES,
           P.IDPERSONA, P.NOMBRE, P.TELEFONO
    FROM CITA C
    JOIN PERSONA P ON P.IDPERSONA = C.IDPERSONA
    WHERE C.FECHA = ?
    ORDER BY C.HORA ASC
  ''', [hoyISO]);
  }

}
