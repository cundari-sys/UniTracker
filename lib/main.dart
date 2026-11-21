import 'package:material_ui/material_ui.dart';
import 'UI/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    const ProviderScope(child: App()),
  );
}
