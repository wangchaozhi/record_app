import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Records extends Table {
  IntColumn get id => integer().autoIncrement()();
  // 发生时间（用于统计）
  DateTimeColumn get occurredAt =>
      dateTime().withDefault(currentDateAndTime)();
  // 持续时长（分钟）
  IntColumn get durationMinutes =>
      integer().withDefault(const Constant(1))();
  // 备注
  TextColumn get note => text().withDefault(const Constant(''))();
  // 更新时间（用于排序）
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Records])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal(QueryExecutor e) : super(e);

  static AppDatabase? _instance;

  factory AppDatabase() {
    if (_instance != null) return _instance!;
    final db = LazyDatabase(() async {
      final Directory dir = await getApplicationDocumentsDirectory();
      final String dbPath = p.join(dir.path, 'record_app.sqlite');
      return NativeDatabase.createInBackground(File(dbPath));
    });
    _instance = AppDatabase._internal(db);
    return _instance!;
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          // 由旧结构（title/content 等）迁移到 occurredAt/duration 等新结构
          if (from < 2) {
            // 简化处理：删除旧表并重建（开发阶段可接受；若需保留数据请实现字段级迁移）
            await migrator.deleteTable('records');
            await migrator.createAll();
          }
        },
      );

  // CRUD helpers
  Future<int> insertRecord(RecordsCompanion entry) =>
      into(records).insert(entry);

  Future<List<Record>> listRecords() =>
      (select(records)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).get();

  Future<Record?> getRecordById(int id) =>
      (select(records)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<bool> updateRecord(RecordsCompanion entry) =>
      update(records).replace(entry);

  Future<int> deleteRecordById(int id) =>
      (delete(records)..where((t) => t.id.equals(id))).go();

  // 统计指定时间区间内的记录数量（含起始，含结束）
  Future<int> countRecordsBetween(DateTime start, DateTime end) async {
    final expr = records.occurredAt.isBiggerOrEqualValue(start) &
        records.occurredAt.isSmallerOrEqualValue(end);
    final query = selectOnly(records)..addColumns([records.id.count()])..where(expr);
    final row = await query.getSingle();
    return row.read(records.id.count()) ?? 0;
  }

  // 一键新增（当前时间 + 默认1分钟）
  Future<int> insertQuickNow({String note = ''}) {
    final now = DateTime.now();
    return into(records).insert(
      RecordsCompanion(
        occurredAt: Value(now),
        durationMinutes: const Value(1),
        note: Value(note),
        updatedAt: Value(now),
      ),
    );
  }

  // 自定义新增
  Future<int> insertCustom({
    required DateTime occurredAt,
    required int durationMinutes,
    String note = '',
  }) {
    final now = DateTime.now();
    return into(records).insert(
      RecordsCompanion(
        occurredAt: Value(occurredAt),
        durationMinutes: Value(durationMinutes),
        note: Value(note),
        updatedAt: Value(now),
      ),
    );
  }
}


