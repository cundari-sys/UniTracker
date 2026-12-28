import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unitrack/model/Model.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:unitrack/UI/DialogBox/ExamDialog.dart';


class ExamList extends ConsumerWidget {
  final int anno;
  const ExamList({super.key, required this.anno});

  Future<bool> _confermaEliminazione(BuildContext context, String nome) async {
    return await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        final onSurface = Theme.of(context).colorScheme.onSurface;
                        return AlertDialog(
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          surfaceTintColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                          iconPadding: const EdgeInsets.only(top: 28, bottom: 16),
                          icon: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(CupertinoIcons.trash, color: Colors.redAccent, size: 32),
                          ),
                          titlePadding: const EdgeInsets.symmetric(horizontal: 24),
                          title: Text(
                            'Elimina Esame',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20, 
                              fontWeight: FontWeight.w800, 
                              letterSpacing: -0.5,
                              color: onSurface,
                            ),
                          ),
                          contentPadding: const EdgeInsets.only(top: 12, bottom: 28, left: 24, right: 24),
                          content: Text(
                            'Sei sicuro di voler rimuovere "$nome" dal libretto? Questa azione non può essere annullata.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: onSurface.withValues(alpha: 0.6),
                              height: 1.3,
                            ),
                          ),
                          actionsPadding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
                          actionsAlignment: MainAxisAlignment.center,
                          actions: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    ),
                                    onPressed: () => Navigator.pop(context, false),
                                    child: Text(
                                      'Annulla',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: onSurface.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    ),
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text(
                                      'Elimina',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ) ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
      final model = ref.watch(modelProvider);
    final esami = model.esamiPerAnno(anno);

    final onSurfaceColor = Theme.of(context).colorScheme.onSurface;
    final surfaceColor = Theme.of(context).colorScheme.surface;

    if (esami.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: onSurfaceColor.withValues(alpha: 0.03),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: onSurfaceColor.withValues(alpha: 0.05),
                    width: 1,
                  ),
                ),
                child: Icon(
                  CupertinoIcons.square_list, 
                  size: 42, 
                  color: onSurfaceColor.withValues(alpha: 0.4)
                ),
              ),
              const SizedBox(height: 24),
              Text(
                "Nessun esame",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: onSurfaceColor.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                anno == 0 
                  ? "Il tuo libretto è vuoto. Aggiungi un esame per iniziare."
                  : "Non ci sono ancora esami registrati per il $anno° anno.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: onSurfaceColor.withValues(alpha: 0.45),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(top: 20, bottom: 120, left: 16, right: 16),
      itemCount: esami.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final esame = esami[index];
        final isSuperato = esame.superato;
        
        final statusColor = isSuperato ? const Color(0xFF10C86E) : onSurfaceColor.withValues(alpha: 0.15);

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSuperato ? statusColor.withValues(alpha: 0.4) : onSurfaceColor.withValues(alpha: 0.08), 
              width: 1,
            ),
            boxShadow: [
              if (isSuperato)
                BoxShadow(
                  color: statusColor.withValues(alpha: 0.15),
                  blurRadius: 24,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Slidable(
              key: ValueKey(esame.id),
              startActionPane: ActionPane(
                motion: const ScrollMotion(),
                dismissible: DismissiblePane(
                  onDismissed: () {},
                  confirmDismiss: () async { return false; }, 
                ),
                children: [
                  SlidableAction(
                    onPressed: (context) {
                      showDialog(
                        context: context,
                        builder: (context) => Examdialog(id: esame.id),
                      );
                    },
                    backgroundColor: Colors.blueAccent.shade400,
                    foregroundColor: Colors.white,
                    icon: CupertinoIcons.pencil,
                    label: 'Modifica',
                  ),
                ],
              ),
              endActionPane: ActionPane(
                motion: const ScrollMotion(),
                dismissible: DismissiblePane(
                  onDismissed: () => ref.read(modelProvider).eliminaEsame(esame.id),
                  confirmDismiss: () => _confermaEliminazione(context, esame.nome),
                ),
                children: [
                  SlidableAction(
                    onPressed: (_) async {
                      if (await _confermaEliminazione(context, esame.nome)) {
                        ref.read(modelProvider).eliminaEsame(esame.id);
                      }
                    },
                    backgroundColor: Colors.redAccent.shade400,
                    foregroundColor: Colors.white,
                    icon: CupertinoIcons.trash,
                    label: 'Rimuovi',
                  ),
                ],
              ),
              child: Container(
                color: surfaceColor,
                child: IntrinsicHeight( 
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 5,
                        color: statusColor,
                      ),
                      Expanded(
                        child: Center(
                          child: ListTile(
                            contentPadding: const EdgeInsets.only(left: 20.0, right: 16.0, top: 12.0, bottom: 12.0),
                            title: Text(
                              esame.nome,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                height: 1.15,
                                color: onSurfaceColor.withValues(alpha: 0.95),
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.book_fill, 
                                    size: 14, 
                                    color: onSurfaceColor.withValues(alpha: 0.35)
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${esame.cfu} CFU',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: onSurfaceColor.withValues(alpha: 0.6),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Icon(
                                    CupertinoIcons.calendar, 
                                    size: 14, 
                                    color: onSurfaceColor.withValues(alpha: 0.35)
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Anno ${esame.anno}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: onSurfaceColor.withValues(alpha: 0.6),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 85,
                        decoration: BoxDecoration(
                          color: isSuperato 
                              ? statusColor.withValues(alpha: 0.08) 
                              : onSurfaceColor.withValues(alpha: 0.02),
                          border: Border(
                            left: BorderSide(
                              color: onSurfaceColor.withValues(alpha: 0.08),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSuperato) ...[
                              Text(
                                '${esame.voto}',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: statusColor,
                                  height: 1.0,
                                  letterSpacing: -1.5,
                                ),
                              ),
                              if (esame.lode == true)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    'LODE',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: statusColor,
                                      letterSpacing: 2.0,
                                    ),
                                  ),
                                ),
                            ] else ...[
                              Icon(
                                CupertinoIcons.time,
                                color: onSurfaceColor.withValues(alpha: 0.35),
                                size: 22,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'DA FARE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: onSurfaceColor.withValues(alpha: 0.35),
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ]
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}