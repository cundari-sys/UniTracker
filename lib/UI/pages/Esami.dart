import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; 
import 'package:unitrack/UI/widgets/ListView/exam_list.dart';


class Esami extends ConsumerWidget {
  const Esami({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
     return ExamList(anno: 0);
  }
}