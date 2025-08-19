import 'package:drift/drift.dart';
import 'package:simple_note/database/tables.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'database.g.dart';

@DriftDatabase(tables: [MemoTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // 메모 관련 쿼리
  Future<List<MemoData>> getAllMemos() => select(memoTable).get();

  Future<int> insertMemo(MemoTableCompanion memo) => into(memoTable).insert(memo);

  Future<bool> updateMemo(MemoData memo) => update(memoTable).replace(memo);

  Future<int> deleteMemo(int id) => (delete(memoTable)..where((tbl) => tbl.id.equals(id))).go();

}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'memo_database.db'));
    return NativeDatabase(file);
  });
}

