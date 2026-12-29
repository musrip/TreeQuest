
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() =>
      _AdminDashboardPageState();
}

class _AdminDashboardPageState
    extends State<AdminDashboardPage> {
  static const green = Color(0xFF216B40);

  final searchController = TextEditingController();

  List<Map<String, dynamic>> records = [];
  List<Map<String, dynamic>> filteredRecords = [];

  int totalTrees = 0;
  int totalPoints = 0;
  int totalRecords = 0;

  bool isLoading = true;
  bool hasError = false;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    loadRecords();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Load all planting records
  Future<void> loadRecords() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final data =
          await DatabaseHelper.instance.getAllRecords();

      if (!mounted) return;

      setState(() {
        records = data;
        totalRecords = data.length;

        totalTrees = data.fold<int>(
          0,
          (sum, record) =>
              sum + (record['quantity'] as int),
        );

        totalPoints = data.fold<int>(
          0,
          (sum, record) =>
              sum + (record['reward_points'] as int),
        );

        filteredRecords =
            filterRecords(searchController.text);

        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  // Search planting records
  List<Map<String, dynamic>> filterRecords(
    String query,
  ) {
    final keyword = query.trim().toLowerCase();

    return records.where((record) {
      final name =
          record['name'].toString().toLowerCase();

      final species =
          record['species_name'].toString().toLowerCase();

      final location =
          record['location'].toString().toLowerCase();

      final id = record['record_id'].toString();

      return name.contains(keyword) ||
          species.contains(keyword) ||
          location.contains(keyword) ||
          id.contains(keyword);
    }).toList();
  }

  void searchRecords(String query) {
    setState(() {
      filteredRecords = filterRecords(query);
    });
  }

  // Display date
  String formatDate(String value) {
    final date = DateTime.tryParse(value);

    if (date == null) return value;

    return '${date.day}/${date.month}/${date.year}';
  }

  // Database date format
  String databaseDate(DateTime date) {
    final month =
        date.month.toString().padLeft(2, '0');

    final day =
        date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  // Notification message
  void showMessage(
    String message, {
    bool success = true,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            success ? green : Colors.red,
      ),
    );
  }

  // Edit planting record
  Future<void> editRecord(
    Map<String, dynamic> record,
  ) async {
    if (isProcessing) return;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return EditRecordDialog(record: record);
      },
    );

    if (result == null || !mounted) return;

    setState(() {
      isProcessing = true;
    });

    try {
      final updated =
          await DatabaseHelper.instance.updateRecord(
        recordId: record['record_id'] as int,
        quantity: result['quantity'] as int,
        location: result['location'] as String,
        plantingDate: result['planting_date'] as String,
      );

      if (!mounted) return;

      if (updated > 0) {
        await loadRecords();

        showMessage(
          'Record updated successfully!',
        );
      } else {
        showMessage(
          'Record could not be updated.',
          success: false,
        );
      }
    } catch (_) {
      showMessage(
        'Failed to update record.',
        success: false,
      );
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  // Delete planting record
  Future<void> deleteRecord(
    Map<String, dynamic> record,
  ) async {
    if (isProcessing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Colors.red,
            size: 45,
          ),
          title: const Text('Delete Record'),
          content: Text(
            'Are you sure you want to delete '
            'Record #${record['record_id']}?\n\n'
            'Name: ${record['name']}\n'
            'Species: ${record['species_name']}\n'
            'Quantity: ${record['quantity']} trees\n\n'
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isProcessing = true;
    });

    try {
      final deleted =
          await DatabaseHelper.instance.deleteRecord(
        record['record_id'] as int,
      );

      if (!mounted) return;

      if (deleted > 0) {
        await loadRecords();

        showMessage(
          'Record deleted successfully!',
        );
      } else {
        showMessage(
          'Record could not be deleted.',
          success: false,
        );
      }
    } catch (_) {
      showMessage(
        'Failed to delete record.',
        success: false,
      );
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  // Logout confirmation
  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      Navigator.popUntil(
        context,
        (route) => route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: green,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: isLoading || isProcessing
                ? null
                : loadRecords,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: isProcessing ? null : logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: isLoading || isProcessing
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : hasError
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 50,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Failed to load records.',
                        ),
                        ElevatedButton(
                          onPressed: loadRecords,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : buildDashboard(),
      ),
    );
  }

  Widget buildDashboard() {
    return RefreshIndicator(
      onRefresh: loadRecords,
      child: ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          // Welcome banner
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
                  Icons.admin_panel_settings,
                  size: 60,
                  color: Colors.white,
                ),

                SizedBox(height: 12),

                Text(
                  'Welcome, Administrator',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Manage TreeQuest planting records.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Statistics
          Row(
            children: [
              Expanded(
                child: statCard(
                  'Records',
                  totalRecords,
                  Icons.assignment,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: statCard(
                  'Trees',
                  totalTrees,
                  Icons.park,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: statCard(
                  'Points',
                  totalPoints,
                  Icons.emoji_events,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Manage Planting Records',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: green,
            ),
          ),

          const SizedBox(height: 16),

          // Search bar
          TextField(
            controller: searchController,
            onChanged: searchRecords,
            decoration: InputDecoration(
              hintText: 'Search planting records...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  searchRecords('');
                },
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(14),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            '${filteredRecords.length} record(s) found',
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 12),

          if (filteredRecords.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('No records found'),
                ],
              ),
            )
          else
            ...filteredRecords.map(
              (record) => recordCard(record),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Statistics card
  Widget statCard(
    String title,
    int value,
    IconData icon,
  ) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 6,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: green,
              size: 30,
            ),

            const SizedBox(height: 8),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: green,
                ),
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Planting record card
  Widget recordCard(
    Map<String, dynamic> record,
  ) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 14),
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
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${record['species_name']}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),

                      Text(
                        'Record #${record['record_id']}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            recordDetail(
              Icons.person,
              'Name',
              '${record['name']}',
            ),

            recordDetail(
              Icons.park,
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
              child: Text(
                '${record['reward_points']} Reward Points',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Edit and Delete buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () => editRecord(record),
                    icon: const Icon(
                      Icons.edit,
                      size: 18,
                    ),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: green,
                      side: const BorderSide(
                        color: green,
                      ),
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () => deleteRecord(record),
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 18,
                    ),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(
                        color: Colors.red,
                      ),
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget recordDetail(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: green,
            size: 18,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              '$label: $value',
              style: const TextStyle(
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Edit Record Dialog
class EditRecordDialog extends StatefulWidget {
  final Map<String, dynamic> record;

  const EditRecordDialog({
    super.key,
    required this.record,
  });

  @override
  State<EditRecordDialog> createState() =>
      _EditRecordDialogState();
}

class _EditRecordDialogState
    extends State<EditRecordDialog> {
  static const green = Color(0xFF216B40);

  final formKey = GlobalKey<FormState>();

  late TextEditingController quantityController;
  late TextEditingController locationController;

  late DateTime selectedDate;

  int rewardPoints = 0;

  @override
  void initState() {
    super.initState();

    quantityController = TextEditingController(
      text: widget.record['quantity'].toString(),
    );

    locationController = TextEditingController(
      text: widget.record['location'].toString(),
    );

    selectedDate = DateTime.tryParse(
          widget.record['planting_date'].toString(),
        ) ??
        DateTime.now();

    if (selectedDate.isAfter(DateTime.now()) ||
        selectedDate.isBefore(DateTime(1900))) {
      selectedDate = DateTime.now();
    }

    rewardPoints =
        (widget.record['quantity'] as int) * 10;
  }

  @override
  void dispose() {
    quantityController.dispose();
    locationController.dispose();
    super.dispose();
  }

  // Calculate reward points
  void calculatePoints(String value) {
    final quantity = int.tryParse(value) ?? 0;

    setState(() {
      rewardPoints = quantity > 0
          ? quantity * 10
          : 0;
    });
  }

  // Select planting date
  Future<void> selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  String formatDate(DateTime date) {
    final month =
        date.month.toString().padLeft(2, '0');

    final day =
        date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  // Save updated information
  void saveChanges() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(
      context,
      {
        'quantity': int.parse(
          quantityController.text.trim(),
        ),
        'location': locationController.text.trim(),
        'planting_date': formatDate(selectedDate),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Edit Record #${widget.record['record_id']}',
        style: const TextStyle(
          color: green,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Name: ${widget.record['name']}',
                ),

                const SizedBox(height: 6),

                Text(
                  'Species: ${widget.record['species_name']}',
                ),

                const SizedBox(height: 20),

                // Quantity
                TextFormField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  onChanged: calculatePoints,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    prefixIcon: Icon(Icons.park),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final quantity = int.tryParse(
                      value?.trim() ?? '',
                    );

                    if (quantity == null ||
                        quantity <= 0) {
                      return 'Enter a valid quantity';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Location
                TextFormField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon:
                        Icon(Icons.location_on),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter location';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Date picker
                InkWell(
                  onTap: selectDate,
                  borderRadius:
                      BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Planting Date',
                      prefixIcon:
                          Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      formatDate(selectedDate),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Updated reward points
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Updated Reward Points',
                        style: TextStyle(
                          color: green,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '$rewardPoints',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        ElevatedButton(
          onPressed: saveChanges,
          style: ElevatedButton.styleFrom(
            backgroundColor: green,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save Changes'),
        ),
      ],
    );
  }
}
