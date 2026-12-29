import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import 'package:unitrack/UI/widgets/Tab/tab_bar.dart';


class Esami extends ConsumerStatefulWidget {
  const Esami({super.key});

  @override
  ConsumerState<Esami> createState() => _EsamiState();
}

class _EsamiState extends ConsumerState<Esami> {
  @override
  Widget build(BuildContext context) {
     return EsamiTabBar();
  }
}