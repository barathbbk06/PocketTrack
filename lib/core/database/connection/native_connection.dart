import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Opens the persistent local SQLite database file for PocketTrack.
QueryExecutor openPocketTrackConnection({
  String fileName = 'pockettrack.sqlite',
}) {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, fileName));
    return NativeDatabase.createInBackground(dbFile);
  });
}
