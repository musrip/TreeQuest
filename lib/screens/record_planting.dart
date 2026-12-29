
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class RecordPlantingPage extends StatefulWidget {
  const RecordPlantingPage({super.key});

  @override
  State<RecordPlantingPage> createState() =>
      _RecordPlantingPageState();
}

class _RecordPlantingPageState
    extends State<RecordPlantingPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final locationController = TextEditingController();

  String? selectedSpecies;
  DateTime selectedDate = DateTime.now();

  int rewardPoints = 0;
  bool isSaving = false;

  static const green = Color(0xFF216B40);

  final List<String> treeSpecies = [
    'Meranti',
    'Mangrove',
    'Angsana',
    'Cengal',
    'Other',
  ];

  // Calculate reward points
  void calculatePoints() {
    final quantity =
        int.tryParse(quantityController.text) ?? 0;

    setState(() {
      rewardPoints = quantity > 0 ? quantity * 10 : 0;
    });
  }

  // Select planting date
  Future<void> selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  // Save record into SQLite database
  Future<void> submitRecord() async {
    if (isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final quantity = int.parse(quantityController.text);
    final earnedPoints = quantity * 10;

    setState(() {
      isSaving = true;
      rewardPoints = earnedPoints;
    });

    try {
      await DatabaseHelper.instance.insertPlantingRecord(
        name: nameController.text.trim(),
        species: selectedSpecies!,
        quantity: quantity,
        location: locationController.text.trim(),
        plantingDate: selectedDate.toIso8601String(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Record saved! You earned $earnedPoints points.',
          ),
          backgroundColor: green,
          duration: const Duration(seconds: 4),
        ),
      );

      // Reset form after successful submission
      _formKey.currentState!.reset();

      nameController.clear();
      quantityController.clear();
      locationController.clear();

      setState(() {
        selectedSpecies = null;
        selectedDate = DateTime.now();
        rewardPoints = 0;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save record: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Tree Planting'),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.park,
                  size: 70,
                  color: green,
                ),

                const SizedBox(height: 10),

                const Text(
                  'New Planting Record',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),

                const SizedBox(height: 24),

                // User Name
                TextFormField(
                  controller: nameController,
                  enabled: !isSaving,
                  decoration: const InputDecoration(
                    labelText: 'User Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Tree Species
                DropdownButtonFormField<String>(
                  initialValue: selectedSpecies,
                  decoration: const InputDecoration(
                    labelText: 'Tree Species',
                    prefixIcon: Icon(Icons.eco),
                    border: OutlineInputBorder(),
                  ),
                  items: treeSpecies.map((species) {
                    return DropdownMenuItem(
                      value: species,
                      child: Text(species),
                    );
                  }).toList(),
                  onChanged: isSaving
                      ? null
                      : (value) {
                          setState(() {
                            selectedSpecies = value;
                          });
                        },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a tree species';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Number of Trees
                TextFormField(
                  controller: quantityController,
                  enabled: !isSaving,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Number of Trees',
                    prefixIcon: Icon(Icons.numbers),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => calculatePoints(),
                  validator: (value) {
                    final quantity =
                        int.tryParse(value ?? '');

                    if (quantity == null ||
                        quantity <= 0) {
                      return 'Enter a valid quantity';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Planting Location
                TextFormField(
                  controller: locationController,
                  enabled: !isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Planting Location',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Please enter a location';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Planting Date
                OutlinedButton.icon(
                  onPressed: isSaving ? null : selectDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    'Planting Date: '
                    '${selectedDate.day}/'
                    '${selectedDate.month}/'
                    '${selectedDate.year}',
                  ),
                ),

                const SizedBox(height: 24),

                // Reward Points Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: green,
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.emoji_events,
                        color: Colors.amber,
                        size: 40,
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Reward Points',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),

                      Text(
                        '$rewardPoints',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const Text(
                        '1 Tree = 10 Points',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Submit Button
                ElevatedButton.icon(
                  onPressed:
                      isSaving ? null : submitRecord,
                  icon: isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.check_circle),
                  label: Text(
                    isSaving
                        ? 'Saving Record...'
                        : 'Submit Record',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
