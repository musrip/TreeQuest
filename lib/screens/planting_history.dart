
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class PlantingHistoryPage extends StatefulWidget {
  const PlantingHistoryPage({super.key});

  @override
  State<PlantingHistoryPage> createState() =>
      _PlantingHistoryPageState();
}

class _PlantingHistoryPageState
    extends State<PlantingHistoryPage> {
  static const green = Color(0xFF216B40);

  List<Map<String, dynamic>> records = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadRecords();
  }

  // Retrieve records from SQLite
  Future<void> loadRecords() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final data =
          await DatabaseHelper.instance.getAllRecords();

      if (!mounted) return;

      setState(() {
        records = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Failed to load planting records.';
        isLoading = false;
      });
    }
  }

  // Format planting date
  String formatDate(String date) {
    final parsed = DateTime.tryParse(date);

    if (parsed == null) return date;

    return '${parsed.day}/${parsed.month}/${parsed.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Planting History'),
        backgroundColor: green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: loadRecords,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: buildBody(),
    );
  }

  Widget buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: green,
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loadRecords,
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (records.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No Planting Records Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text('Start planting to earn reward points!'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadRecords,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: records.length,
        itemBuilder: (context, index) {
          final record = records[index];

          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: green,
                        child: Icon(
                          Icons.park,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${record['species_name']}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: green,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 24),

                  recordDetail(
                    Icons.person,
                    'User',
                    '${record['name']}',
                  ),

                  recordDetail(
                    Icons.numbers,
                    'Quantity',
                    '${record['quantity']} trees',
                  ),

                  recordDetail(
                    Icons.location_on,
                    'Location',
                    '${record['location']}',
                  ),

                  recordDetail(
                    Icons.calendar_today,
                    'Date',
                    formatDate(
                      '${record['planting_date']}',
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '+${record['reward_points']} Points',
                          style: const TextStyle(
                            color: green,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget recordDetail(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: green),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$label: $value',
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
