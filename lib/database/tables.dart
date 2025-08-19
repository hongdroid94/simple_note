import 'package:drift/drift.dart';

/// drift 를 활용한 orm database
@DataClassName('MemoData')
class MemoTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}