import 'package:flutter/material.dart';
import 'package:grind/screens/login/login.dart';
import 'package:grind/services/auth.dart';
import 'package:provider/provider.dart';
import 'package:grind/services/models.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService().userStream,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final user = Provider.of<UserData>(context);

          final logs = user.logs;
          final goals = user.goals;

          final stats = _computeStats(goals: goals, logs: logs);

          return Scaffold(
            appBar: AppBar(title: const Text("Home")),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: goals.length,
                    itemBuilder: (context, index) {
                      final goal = goals[index];
                      final s = stats[goal.name]!;
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            goal.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "Target: ${goal.targetReps} ${goal.unit} • Days: ${goal.days.join(", ")}\n"
                            "Streak: ${s.streak} • 7d: ${s.sum7d} • 30d: ${s.sum30d}",
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showLogSheet(context, goal),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => Dialog(child: NewGoal()),
                );
              },
              child: const Icon(Icons.add),
            ),
          );
        } else if (snapshot.hasError ||
            snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: Text("Loading...")));
        } else {
          return const LoginScreen();
        }
      },
    );
  }

  // Bottom sheet for logging progress
  void _showLogSheet(BuildContext context, Goal goal) {
    final controller = TextEditingController(text: goal.targetReps.toString());
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                runSpacing: 12,
                children: [
                  Text(
                    "Log ${goal.name}",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text("Target today: ${goal.targetReps} ${goal.unit}"),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Reps (${goal.unit})",
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text("Mark complete"),
                          onPressed: () async {
                            final reps = goal.targetReps;
                            await _addLog(
                              goalName: goal.name,
                              reps: reps.toInt(),
                            );
                            if (mounted) Navigator.pop(context);
                            setState(() {}); // trigger recompute
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          icon: const Icon(Icons.save),
                          label: const Text("Save reps"),
                          onPressed: () async {
                            final reps = int.tryParse(controller.text) ?? 0;
                            await _addLog(goalName: goal.name, reps: reps);
                            if (mounted) Navigator.pop(context);
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Replace with your Firestore write
  Future<void> _addLog({required String goalName, required int reps}) async {
    // TODO: persist a new Log(goal: goalName, reps: reps, timestamp: DateTime.now())
    // Example with Provider (pseudo):
    // await context.read<DataService>().addLog(goalName, reps);
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }
}

/// ===== Stats computation =====

class _GoalStats {
  final int streak;
  final int sum7d;
  final int sum30d;
  const _GoalStats({
    required this.streak,
    required this.sum7d,
    required this.sum30d,
  });
}

Map<String, _GoalStats> _computeStats({
  required List<Goal> goals,
  required List<Log> logs,
}) {
  // Group logs by goal and by local date
  final Map<String, Map<DateTime, int>> byGoalDate = {};
  for (final log in logs) {
    final g = log.goal;
    final d = _dateOnly(log.timestamp);
    byGoalDate.putIfAbsent(g, () => {});
    byGoalDate[g]![d] = ((byGoalDate[g]![d] ?? 0) + log.reps).toInt();
  }

  final today = _dateOnly(DateTime.now());
  final sevenDaysAgo = today.subtract(
    const Duration(days: 6),
  ); // inclusive window (7 days)
  final thirtyDaysAgo = today.subtract(
    const Duration(days: 29),
  ); // inclusive (30 days)

  int sumInWindow(String goalName, DateTime from) {
    final map = byGoalDate[goalName];
    if (map == null) return 0;
    int sum = 0;
    map.forEach((date, reps) {
      if (!date.isBefore(from) && !date.isAfter(today)) sum += reps;
    });
    return sum;
  }

  // Compute streak: count back over eligible weekdays only
  int computeStreak(Goal g) {
    final allowed = g.days.toSet(); // 1=Mon..7=Sun
    int streak = 0;
    DateTime cursor = today;

    while (true) {
      final dow = _isoDow(cursor); // 1..7
      if (!allowed.contains(dow)) {
        // skip non-goal days without breaking streak
        cursor = cursor.subtract(const Duration(days: 1));
        continue;
      }
      final done = (byGoalDate[g.name]?[cursor] ?? 0) > 0;
      if (done) {
        streak += 1;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  final Map<String, _GoalStats> out = {};
  for (final g in goals) {
    out[g.name] = _GoalStats(
      streak: computeStreak(g),
      sum7d: sumInWindow(g.name, sevenDaysAgo),
      sum30d: sumInWindow(g.name, thirtyDaysAgo),
    );
  }
  return out;
}

DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
int _isoDow(DateTime d) => d.weekday; // 1=Mon ... 7=Sun

class NewGoal extends StatelessWidget {
  const NewGoal({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('This is a typical dialog.'),
        const SizedBox(height: 15),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Close'),
        ),
      ],
    );
  }
}
