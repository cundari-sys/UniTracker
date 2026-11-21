import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import 'package:unitrack/UI/widgets/Tab/tab_bar.dart';


class Esami extends ConsumerWidget {
  const Esami({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
     return EsamiTabBar();
  }
}