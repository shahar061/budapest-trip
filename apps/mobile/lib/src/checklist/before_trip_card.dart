import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/checklist.dart';
import '../data/expenses.dart';
import '../data/models.dart';
import '../theme.dart';
import 'checklist_screen.dart';

/// The checklist's progress and its next task, at the top of לו״ז until the trip starts.
class BeforeTripCard extends ConsumerWidget {
  const BeforeTripCard({super.key, required this.trip, required this.now});

  final Trip trip;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (daysBetween(now, trip.startDate) < 0) return const SizedBox.shrink();
    final list = ref.watch(checklistProvider(trip.id)).value;
    final members = ref.watch(membersProvider(trip.id)).value ?? const <Member>[];
    final me = ref.watch(meProvider);
    if (list == null) return const SizedBox.shrink();

    final p = list.progressOf(me, ChecklistKind.task);
    final next = list.nextUp(me);
    final due = next?.dueOn(trip);
    final String line;
    if (list.tasks.isEmpty) {
      line = 'רשימה מוכנה לפי היעד, בלחיצה אחת';
    } else if (next == null) {
      line = 'כל המשימות בוצעו';
    } else {
      line = [
        'הבא בתור: ${next.title}',
        if (due != null) 'עד ${dueDate(due)}',
        if (next.assignee != null) memberName(members, next.assignee, me),
      ].join(' · ');
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Sunset.ink,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => context.push('/t/${trip.id}/checklist'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        list.tasks.isEmpty ? 'להכין רשימה לפני הטיול' : 'לפני הטיול',
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (p.total > 0)
                      Text('${p.done} מתוך ${p.total}', style: const TextStyle(color: Sunset.sun, fontSize: 14, fontWeight: FontWeight.w700))
                    else
                      const Icon(Icons.arrow_forward_rounded, color: Sunset.sun),
                  ],
                ),
                if (p.total > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: p.done / p.total,
                      minHeight: 8,
                      color: Sunset.sun,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFE6DFF5), fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
