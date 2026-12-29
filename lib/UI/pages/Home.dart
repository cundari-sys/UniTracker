import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/model/Model.dart';
import '../widgets/CfuWidget.dart';
import '../widgets/buttons/ChangeTheme.dart';
import '../widgets/buttons/AddExamBt.dart';
import '../widgets/buttons/GoSimulate.dart';
import 'package:unitrack/UI/DialogBox/NameBox.dart';

class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  @override
  ConsumerState<Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<Home> {
  @override
  Widget build(BuildContext context) {
    final model = ref.watch(modelProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final titleColor = isDark ? const Color(0xFFF3F6FA) : const Color(0xFF11151C);
    final iconColor = isDark ? const Color(0xFF38E0FF) : const Color(0xFF0099CC);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFF00D2FF).withValues(alpha: isDark ? 0.28 : 0.24),
                                const Color(0xFF0088FF).withValues(alpha: isDark ? 0.14 : 0.10),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF00D2FF).withValues(alpha: isDark ? 0.55 : 0.45),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00B8FF).withValues(alpha: isDark ? 0.24 : 0.18),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            CupertinoIcons.house_fill,
                            size: 19,
                            color: iconColor,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Flexible(
                          child: Text(
                            'Bentornato, ${model.nomestudente ?? "Studente"}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    const Center(
                      child: Column(
                        children: [
                          CfuCard(),
                          SizedBox(height: 50),
                          AddExamBt(),
                          SizedBox(height: 30),
                          GoSimulate(),
                          SizedBox(height: 30),
                          Changetheme(),

                          SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (model.isNameEmpty)
            const Namebox(),
        ],
      ),
    );
  }
}