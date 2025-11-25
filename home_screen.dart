import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import 'add_swap_screen.dart';
import 'tracker_screen.dart';        

class HomeScreen extends StatefulWidget {
  final int userId;
  const HomeScreen({required this.userId, super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Map<String, dynamic>>> _swaps;
  late Future<int> _streak;

  void _loadData() {
    setState(() {
      _swaps = DatabaseHelper.instance.getAllSwaps(widget.userId);
      _streak = DatabaseHelper.instance.getStreak(widget.userId);
    });
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Swap'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TrackerScreen(userId: widget.userId)),
              );
            },
          )
        ],
      ),
      body: Column(
        children: [
          FutureBuilder<int>(
            future: _streak,
            builder: (_, snap) {
              final streak = snap.data ?? 0;
              return Card(
                margin: const EdgeInsets.all(16),
                child: ListTile(
                  leading: const Icon(Icons.whatshot, color: Colors.orange, size: 40),
                  title: const Text('Current Streak', style: TextStyle(fontSize: 18)),
                  trailing: Text('$streak days', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                ),
              );
            },
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Log New Swap'),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => AddSwapScreen(userId: widget.userId)));
              _loadData();
            },
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _swaps,
              builder: (_, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final list = snapshot.data!;
                if (list.isEmpty) return const Center(child: Text('No swaps yet – start today!'));

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final s = list[i];
                    final completed = s['completed'] == 1;
                    return ListTile(
                      title: Text('${s['bad_habit']} → ${s['good_swap']}'),
                      subtitle: Text('${DateFormat('MMM dd, yyyy').format(DateTime.parse(s['logged_at']))} • ${s['duration_minutes']} min'),
                      trailing: completed
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : ElevatedButton(
                              child: const Text('Done'),
                              onPressed: () async {
                                await DatabaseHelper.instance.completeSwap(s['id']);
                                _loadData();
                              },
                            ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}