import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';

class AddSwapScreen extends StatefulWidget {
  final int userId;
  const AddSwapScreen({required this.userId, super.key});

  @override
  State<AddSwapScreen> createState() => _AddSwapScreenState();
}

class _AddSwapScreenState extends State<AddSwapScreen> {
  final _bad = TextEditingController();
  final _good = TextEditingController();
  int _minutes = 10;
  final String _today = DateFormat('yyyy-MM-dd').format(DateTime.now());

  final suggestions = [
    {'bad': 'Social media scrolling', 'good': 'Deep breathing / meditation'},
    {'bad': 'Late night snacking', 'good': 'Drinking herbal tea'},
    {'bad': 'TV binge', 'good': 'Reading a book'},
    {'bad': 'Procrastinating', 'good': '5-minute task start'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Swap')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Quick suggestions:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ...suggestions.map((s) => ListTile(
                  title: Text('${s['bad']} → ${s['good']}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle),
                    onPressed: () {
                      _bad.text = s['bad']!;
                      _good.text = s['good']!;
                    },
                  ),
                )),
            const Divider(),
            TextField(controller: _bad, decoration: const InputDecoration(labelText: 'Bad habit')),
            TextField(controller: _good, decoration: const InputDecoration(labelText: 'Good replacement')),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Duration:'),
                Text('$_minutes min', style: const TextStyle(fontSize: 18)),
              ],
            ),
            Slider(
              value: _minutes.toDouble(),
              min: 5,
              max: 60,
              divisions: 11,
              onChanged: (v) => setState(() => _minutes = v.round()),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                if (_bad.text.isEmpty || _good.text.isEmpty) return;
                await DatabaseHelper.instance.logSwap(
                  userId: widget.userId,
                  bad: _bad.text,
                  good: _good.text,
                  minutes: _minutes,
                  date: _today,
                );
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Save Swap'),
            ),
          ],
        ),
      ),
    );
  }
}