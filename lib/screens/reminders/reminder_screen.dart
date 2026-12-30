import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/reminder_service.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  final List<String> _types = [
    'Irrigation',
    'Fertiliser',
    'Pesticide Spray',
    'Sowing',
    'Harvesting',
    'Other',
  ];

  String _selectedType = 'Irrigation';
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addReminder() async {
    _titleController.clear();
    _notesController.clear();
    _selectedType = 'Irrigation';

    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Farming Reminder'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Reminder title',
                        hintText: 'e.g. Water the wheat field',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedType,
                      decoration: const InputDecoration(labelText: 'Activity'),
                      items: _types.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => _selectedType = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_month),
                      title: const Text('Date'),
                      subtitle: Text(
                        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365 * 5),
                          ),
                        );
                        if (date != null) {
                          setDialogState(() => selectedDate = date);
                        }
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time),
                      title: const Text('Time'),
                      subtitle: Text(selectedTime.format(context)),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );
                        if (time != null) {
                          setDialogState(() => selectedTime = time);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Save Reminder'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true) return;

    if (_titleController.text.trim().isEmpty) {
      _showMessage('Please enter a reminder title.');
      return;
    }

    final scheduledAt = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    if (scheduledAt.isBefore(DateTime.now())) {
      _showMessage('Please select a future date and time.');
      return;
    }

    setState(() => _saving = true);

    try {
      await ReminderService.addReminder(
        title: _titleController.text.trim(),
        type: _selectedType,
        notes: _notesController.text.trim(),
        scheduledAt: scheduledAt,
      );
      if (mounted) _showMessage('Reminder saved and notification scheduled.');
    } catch (e) {
      if (mounted) _showMessage('Could not save reminder: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'Irrigation':
        return Icons.water_drop_outlined;
      case 'Fertiliser':
        return Icons.grass;
      case 'Pesticide Spray':
        return Icons.pest_control;
      case 'Sowing':
        return Icons.agriculture;
      case 'Harvesting':
        return Icons.spa;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Farming Reminders')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saving ? null : _addReminder,
        icon: const Icon(Icons.add_alert),
        label: const Text('Add Reminder'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ReminderService.getReminders(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final reminders = snapshot.data?.docs ?? [];

          if (reminders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.notifications_none,
                        size: 64, color: Colors.green.shade700),
                    const SizedBox(height: 12),
                    const Text(
                      'No reminders yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add a reminder for irrigation, fertiliser, '
                      'spraying or harvesting.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: reminders.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/reminder_irrigation.jpg',
                      height: 155,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }

              final doc = reminders[index - 1];
              final data = doc.data();
              final date = (data['scheduledAt'] as Timestamp).toDate();
              final type = data['type'] as String? ?? 'Other';
              final reminderType = type.toLowerCase();
              final reminderImage = reminderType.contains('irrigation')
                  ? 'assets/images/reminder_irrigation.jpg'
                  : reminderType.contains('sowing')
                      ? 'assets/images/reminder_sowing.jpg'
                      : reminderType.contains('spray') ||
                              reminderType.contains('pesticide')
                          ? 'assets/images/reminder_spraying.jpg'
                          : reminderType.contains('harvest')
                              ? 'assets/images/reminder_harvest.jpg'
                              : null;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: reminderImage == null
                      ? CircleAvatar(
                          backgroundColor: Colors.green.shade50,
                          child: Icon(_iconFor(type),
                              color: Colors.green.shade800),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            reminderImage,
                            width: 58,
                            height: 58,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return CircleAvatar(
                                backgroundColor: Colors.green.shade50,
                                child: Icon(_iconFor(type),
                                    color: Colors.green.shade800),
                              );
                            },
                          ),
                        ),
                  title: Text(
                    data['title'] ?? 'Reminder',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '$type\n${date.day}/${date.month}/${date.year} '
                      'at ${TimeOfDay.fromDateTime(date).format(context)}'
                      '${(data['notes'] ?? '').toString().isEmpty ? '' : '\n${data['notes']}'}',
                    ),
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Delete reminder',
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      try {
                        await ReminderService.deleteReminder(doc.id);
                        if (mounted) _showMessage('Reminder deleted.');
                      } catch (e) {
                        if (mounted) _showMessage('Delete failed: $e');
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
