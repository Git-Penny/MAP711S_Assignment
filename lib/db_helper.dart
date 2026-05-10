import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {

  static Database? _db;

  /* =========================
     DATABASE
     ========================= */

  static Future<Database> get database async {

    if (_db != null) return _db!;

    _db = await initDB();

    return _db!;
  }

  static Future<Database> initDB() async {

    final path =
    join(await getDatabasesPath(), 'garage.db');

    return await openDatabase(

      path,

      version: 11,

      onConfigure: (db) async {
        await db.execute(
            "PRAGMA foreign_keys = ON");
      },

      /* =========================
         CREATE TABLES
         ========================= */

      onCreate: (db, version) async {

        /* =========================
           USERS
           ========================= */

        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT,
            role TEXT
          )
        ''');

        /* =========================
           VEHICLES
           ========================= */

        await db.execute('''
          CREATE TABLE vehicles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            owner TEXT NOT NULL,
            plateNumber TEXT NOT NULL,
            carName TEXT,
            model TEXT,
            condition TEXT,
            kilometers TEXT,
            fuelType TEXT,
            status TEXT,
            collectedBy TEXT,
            collectedDate TEXT,
            lastCheckIn TEXT
          )
        ''');

        /* =========================
           SERVICE TYPES
           ========================= */

        await db.execute('''
          CREATE TABLE service_types (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            description TEXT,
            steps TEXT,
            icon TEXT
          )
        ''');

        /* =========================
           MECHANICS
           ========================= */

        await db.execute('''
          CREATE TABLE mechanics (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            contact TEXT,
            address TEXT,
            dob TEXT,
            specialisation TEXT,
            username TEXT,
            password TEXT,
            image TEXT
          )
        ''');

        /* =========================
           VEHICLE SERVICES
           ========================= */

        await db.execute('''
          CREATE TABLE vehicle_services (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicleId INTEGER,
            serviceTypeId INTEGER,
            mechanicId INTEGER,
            status TEXT,
            date TEXT,

            FOREIGN KEY (vehicleId)
            REFERENCES vehicles(id)
            ON DELETE CASCADE,

            FOREIGN KEY (mechanicId)
            REFERENCES mechanics(id)
          )
        ''');

        /* =========================
           REPORTS
           ========================= */

        await db.execute('''
          CREATE TABLE reports (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicleId INTEGER,
            owner TEXT,
            plateNumber TEXT,
            carName TEXT,
            model TEXT,
            condition TEXT,
            kilometers TEXT,
            fuelType TEXT,
            completedTasks INTEGER,
            totalTasks INTEGER,
            dateTime TEXT,

            FOREIGN KEY (vehicleId)
            REFERENCES vehicles(id)
            ON DELETE CASCADE
          )
        ''');

        /* =========================
           DEFAULT ADMIN
           ========================= */

        await db.insert('users', {
          "username": "admin",
          "password": "1234",
          "role": "admin",
        });
      },

      /* =========================
         UPGRADES
         ========================= */

      onUpgrade: (
          db,
          oldVersion,
          newVersion,
          ) async {

        if (oldVersion < 11) {

          await db.execute('''
            ALTER TABLE vehicles
            ADD COLUMN condition TEXT
          ''');

          await db.execute('''
            ALTER TABLE vehicles
            ADD COLUMN kilometers TEXT
          ''');

          await db.execute('''
            ALTER TABLE vehicles
            ADD COLUMN fuelType TEXT
          ''');

          await db.execute('''
            ALTER TABLE vehicles
            ADD COLUMN status TEXT
          ''');

          await db.execute('''
            ALTER TABLE vehicles
            ADD COLUMN collectedBy TEXT
          ''');

          await db.execute('''
            ALTER TABLE vehicles
            ADD COLUMN collectedDate TEXT
          ''');
        }
      },
    );
  }

  /* =========================
     USERS
     ========================= */

  static Future<Map<String, dynamic>?>
  loginUser(
      String username,
      String password,
      ) async {

    final db = await database;

    final result = await db.query(
      'users',
      where:
      'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  static Future<int> createUser(
      Map<String, dynamic> user) async {

    final db = await database;

    return await db.insert(
      'users',
      user,
    );
  }

  static Future<List<Map<String, dynamic>>>
  getUsers() async {

    final db = await database;

    return await db.query('users');
  }

  static Future<void> deleteUser(
      int id) async {

    final db = await database;

    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /* =========================
     VEHICLES
     ========================= */

  static Future<int> insertVehicle(
      Map<String, dynamic> vehicle) async {

    final db = await database;

    vehicle['lastCheckIn'] ??=
        DateTime.now().toIso8601String();

    vehicle['status'] ??=
    "Checked In";

    vehicle['collectedBy'] ??= "";

    vehicle['collectedDate'] ??= "";

    return await db.insert(
      'vehicles',
      vehicle,
    );
  }

  static Future<List<Map<String, dynamic>>>
  getVehicles() async {

    final db = await database;

    return await db.query(
      'vehicles',
      orderBy: 'id DESC',
    );
  }

  static Future<void> updateVehicle(
      int id,
      Map<String, dynamic> data,
      ) async {

    final db = await database;

    await db.update(
      'vehicles',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> deleteVehicle(
      int id) async {

    final db = await database;

    await db.delete(
      'vehicles',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /* =========================
     COLLECT VEHICLE
     ========================= */

  static Future<void> collectVehicle({
    required int id,
    required String collectedBy,
    required String collectedDate,
  }) async {

    final db = await database;

    await db.update(
      'vehicles',
      {
        "status": "Collected",
        "collectedBy": collectedBy,
        "collectedDate": collectedDate,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /* =========================
     UPDATE VEHICLE STATUS
     ========================= */

  static Future<void> updateVehicleStatus({
    required int id,
    required String status,
  }) async {

    final db = await database;

    await db.update(
      'vehicles',
      {
        "status": status,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /* =========================
     MARK VEHICLE AS COMPLETED
     ========================= */

  static Future<void> completeRepair(
      int id) async {

    final db = await database;

    await db.update(
      'vehicles',
      {
        "status": "Completed",
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /* =========================
     GET VEHICLE STATUS
     ========================= */

  static Future<String> getVehicleStatus(
      int id) async {

    final db = await database;

    final result = await db.query(
      'vehicles',
      columns: ['status'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return result.first['status']
      as String;
    }

    return "Unknown";
  }

  /* =========================
     GET VEHICLES BY STATUS
     ========================= */

  static Future<List<Map<String, dynamic>>>
  getVehiclesByStatus(
      String status) async {

    final db = await database;

    return await db.query(
      'vehicles',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'id DESC',
    );
  }

  /* =========================
     SERVICE TYPES
     ========================= */

  static Future<List<Map<String, dynamic>>>
  getServiceTypes() async {

    final db = await database;

    return await db.query(
      'service_types',
      orderBy: 'id DESC',
    );
  }

  /* =========================
     VEHICLE SERVICES
     ========================= */

  static Future<void> assignService(
      int vehicleId,
      int serviceTypeId,
      ) async {

    final db = await database;

    await db.insert(
      'vehicle_services',
      {
        "vehicleId": vehicleId,
        "serviceTypeId": serviceTypeId,
        "mechanicId": null,
        "status": "Pending",
        "date":
        DateTime.now().toIso8601String(),
      },
    );
  }

  static Future<void> updateServiceStatus(
      int id,
      String status,
      ) async {

    final db = await database;

    await db.update(
      'vehicle_services',
      {"status": status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> assignMechanic(
      int serviceId,
      int mechanicId,
      ) async {

    final db = await database;

    await db.update(
      'vehicle_services',
      {"mechanicId": mechanicId},
      where: 'id = ?',
      whereArgs: [serviceId],
    );
  }

  static Future<List<Map<String, dynamic>>>
  getVehicleServices(
      int vehicleId) async {

    final db = await database;

    return await db.rawQuery('''

      SELECT 
        vs.*,
        st.name,
        st.description,
        m.name AS mechanicName

      FROM vehicle_services vs

      JOIN service_types st
      ON vs.serviceTypeId = st.id

      LEFT JOIN mechanics m
      ON vs.mechanicId = m.id

      WHERE vs.vehicleId = ?

      ORDER BY vs.date DESC

    ''', [vehicleId]);
  }

  /* =========================
     REPORTS
     ========================= */

  static Future<void> insertReport(
      Map<String, dynamic> report) async {

    final db = await database;

    report['dateTime'] ??=
        DateTime.now().toIso8601String();

    await db.insert(
      'reports',
      report,
    );
  }

  static Future<List<Map<String, dynamic>>>
  getReports() async {

    final db = await database;

    return await db.query(
      'reports',
      orderBy: 'id DESC',
    );
  }

  static Future<void> deleteReport(
      int id) async {

    final db = await database;

    await db.delete(
      'reports',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> clearReports()
  async {

    final db = await database;

    await db.delete('reports');
  }

  /* =========================
     MECHANICS
     ========================= */

  static Future<Map<String, dynamic>?>
  loginMechanic(
      String username,
      String password,
      ) async {

    final db = await database;

    final result = await db.query(
      'mechanics',
      where:
      'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  static Future<void> insertMechanic(
      Map<String, dynamic> mechanic)
  async {

    final db = await database;

    await db.insert(
      'mechanics',
      mechanic,
    );
  }

  static Future<List<Map<String, dynamic>>>
  getMechanics() async {

    final db = await database;

    return await db.query(
      'mechanics',
      orderBy: 'id DESC',
    );
  }

  static Future<void> deleteMechanic(
      int id) async {

    final db = await database;

    await db.delete(
      'mechanics',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /* =========================
     DASHBOARD COUNTS
     ========================= */

  static Future<int> getVehicleCount()
  async {

    final db = await database;

    final result = await db.rawQuery(
        'SELECT COUNT(*) FROM vehicles');

    return Sqflite.firstIntValue(result)
        ?? 0;
  }

  static Future<int> getServiceCount()
  async {

    final db = await database;

    final result = await db.rawQuery(
        'SELECT COUNT(*) FROM vehicle_services');

    return Sqflite.firstIntValue(result)
        ?? 0;
  }

  static Future<int> getReportCount()
  async {

    final db = await database;

    final result = await db.rawQuery(
        'SELECT COUNT(*) FROM reports');

    return Sqflite.firstIntValue(result)
        ?? 0;
  }

  /* =========================
     RECENT ACTIVITY
     ========================= */

  static Future<List<Map<String, dynamic>>>
  getRecentActivity() async {

    final db = await database;

    final vehicles = await db.query(
      'vehicles',
      orderBy: 'lastCheckIn DESC',
      limit: 3,
    );

    final services =
    await db.rawQuery('''

      SELECT vs.date, st.name

      FROM vehicle_services vs

      JOIN service_types st
      ON vs.serviceTypeId = st.id

      ORDER BY vs.date DESC

      LIMIT 3

    ''');

    final reports = await db.query(
      'reports',
      orderBy: 'dateTime DESC',
      limit: 3,
    );

    List<Map<String, dynamic>>
    activity = [];

    for (var v in vehicles) {

      activity.add({

        "type": "vehicle",

        "title":
        "${v['carName']} added",

        "time":
        v['lastCheckIn'] ?? "",
      });
    }

    for (var s in services) {

      activity.add({

        "type": "service",

        "title":
        "Service: ${s['name']}",

        "time":
        s['date'] ?? "",
      });
    }

    for (var r in reports) {

      activity.add({

        "type": "report",

        "title":
        "Report for ${r['carName']}",

        "time":
        r['dateTime'] ?? "",
      });
    }

    activity.sort(
            (a, b) =>
            b['time'].compareTo(
                a['time']));

    return activity.take(5).toList();
  }
}