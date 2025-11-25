import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/database_helper.dart';

class TrackerScreen extends StatelessWidget {
  final int userId;
  const TrackerScreen({required this.userId, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress Tracker')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: DatabaseHelper.instance.getAllSwaps(userId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final swaps = snapshot.data!;
          final completed = swaps.where((s) => s['completed'] == 1).length;
          final pending = swaps.length - completed;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                SizedBox(
                  height: 300,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 4,
                      centerSpaceRadius: 50,
                      sections: [
                        PieChartSectionData(
                          value: completed.toDouble(),
                          color: Colors.green,
                          title: 'Done\n$completed',
                          radius: 60,
                          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        PieChartSectionData(
                          value: pending.toDouble() == 0 ? 0.1 : pending.toDouble(),
                          color: Colors.orange,
                          title: 'Pending\n$pending',
                          radius: 60,
                          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Text('Total swaps: ${swaps.length}', style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 20),
                FutureBuilder<int>(
                  future: DatabaseHelper.instance.getStreak(userId),
                  builder: (_, snap) {
                    return Text('Current streak: ${snap.data ?? 0} days 🔥',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}