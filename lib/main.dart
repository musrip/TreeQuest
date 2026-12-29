
import 'package:flutter/material.dart';
import 'screens/record_planting.dart';
import 'screens/planting_history.dart';
import 'screens/tree_information.dart';
import 'screens/admin_login.dart';
import 'database/database_helper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TreeQuestApp());
}

class TreeQuestApp extends StatelessWidget {
  const TreeQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TreeQuest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF216B40),
        ),
        scaffoldBackgroundColor:
            const Color(0xFFF0F7EE),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const green = Color(0xFF216B40);

  int totalTrees = 0;
  int totalPoints = 0;

  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  // Load dashboard statistics
  Future<void> loadStatistics() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final trees =
          await DatabaseHelper.instance.getTotalTrees();

      final points =
          await DatabaseHelper.instance.getTotalPoints();

      if (!mounted) return;

      setState(() {
        totalTrees = trees;
        totalPoints = points;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load statistics'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TreeQuest',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed:
                isLoading ? null : loadStatistics,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Statistics',
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadStatistics,
          child: SingleChildScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                // Welcome Banner
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: green,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.park,
                        size: 80,
                        color: Colors.white,
                      ),

                      SizedBox(height: 12),

                      Text(
                        'Plant Today, Protect Tomorrow',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      SizedBox(height: 8),

                      Text(
                        'SDG 15 - Life on Land',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Dashboard Statistics
                Row(
                  children: [
                    Expanded(
                      child: statCard(
                        'Trees Planted',
                        isLoading
                            ? '...'
                            : hasError
                                ? '--'
                                : '$totalTrees',
                        Icons.park,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: statCard(
                        'Reward Points',
                        isLoading
                            ? '...'
                            : hasError
                                ? '--'
                                : '$totalPoints',
                        Icons.emoji_events,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Main Menu',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),

                const SizedBox(height: 12),

                menuCard(
                  'Record Tree Planting',
                  Icons.add_circle_outline,
                  const RecordPlantingPage(),
                ),

                menuCard(
                  'Planting History',
                  Icons.history,
                  const PlantingHistoryPage(),
                ),

                menuCard(
                  'Tree Information',
                  Icons.eco,
                  const TreeInformationPage(),
                ),

                menuCard(
                  'Admin Login',
                  Icons.admin_panel_settings,
                  const AdminLoginPage(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Statistics Card
  Widget statCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              color: green,
              size: 35,
            ),

            const SizedBox(height: 8),

            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Main Menu Navigation
  Widget menuCard(
    String title,
    IconData icon,
    Widget page,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Icon(
          icon,
          color: green,
          size: 30,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: green,
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => page,
            ),
          );

          if (mounted) {
            await loadStatistics();
          }
        },
      ),
    );
  }
}
