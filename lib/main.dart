import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:material_ui/material_ui.dart';
import 'UI/App.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  // Su Linux e Windows sqflite ha bisogno del motore FFI
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(
    const ProviderScope(child: App()),
  );
}
