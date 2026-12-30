import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/farm_model.dart';
import '../../models/crop_model.dart';
import '../../services/database_service.dart';

const Color farmGreen = Color(0xFF1F6B45);
const Color farmBackground = Color(0xFFF3F7F2);

class FarmScreen extends StatelessWidget {
  const FarmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login to view your farms.')),
      );
    }

    final database = DatabaseService();

    return Scaffold(
      backgroundColor: farmBackground,
      appBar: AppBar(
        title: const Text('My Farm'),
        backgroundColor: farmBackground,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: farmGreen,
        foregroundColor: Colors.white,
        onPressed: () => _openFarmForm(context, user.uid),
        icon: const Icon(Icons.add),
        label: const Text('Add Farm'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: database.getFarms(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Unable to load farms. Please check your connection and Firebase permissions.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.agriculture, size: 76, color: farmGreen),
                    const SizedBox(height: 16),
                    const Text(
                      'No farms added yet',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add your first farm to manage your land and crops.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => _openFarmForm(context, user.uid),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Your First Farm'),
                      style: FilledButton.styleFrom(
                        backgroundColor: farmGreen,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 90),
            itemCount: docs.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/my_farm_banner.jpg',
                      height: 165,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }

              final doc = docs[index - 1];
              final farm = FarmModel.fromMap(doc.data(), doc.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFDDF3E5),
                            child: Icon(Icons.grass, color: farmGreen),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              farm.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _openFarmForm(
                                  context,
                                  user.uid,
                                  farm: farm,
                                );
                              } else if (value == 'delete') {
                                _confirmDelete(context, user.uid, farm);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit Farm'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete Farm'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _detail(
                        Icons.square_foot,
                        'Area: ${farm.area} ${farm.areaUnit}',
                      ),
                      _detail(Icons.landscape, 'Soil: ${farm.soilType}'),
                      _detail(
                        Icons.location_on,
                        'Location: ${farm.location}',
                      ),
                      if (farm.notes.isNotEmpty)
                        _detail(Icons.notes, 'Notes: ${farm.notes}'),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: farmGreen,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CropScreen(
                                  farmId: farm.id,
                                  farmName: farm.name,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.grass),
                          label: const Text('Manage Crops'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Widget _detail(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Icon(icon, size: 18, color: farmGreen),
          const SizedBox(width: 9),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Future<void> _openFarmForm(
    BuildContext context,
    String uid, {
    FarmModel? farm,
  }) async {
    final result = await showDialog<FarmModel>(
      context: context,
      builder: (_) => _FarmFormDialog(farm: farm),
    );

    if (result == null) return;

    try {
      final db = DatabaseService();
      if (farm == null) {
        await db.addFarm(uid, result.toMap());
      } else {
        await db.updateFarm(uid, farm.id, result.toMap());
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              farm == null
                  ? 'Farm added successfully'
                  : 'Farm updated successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save farm: $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String uid,
    FarmModel farm,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Farm?'),
        content: Text(
          'Delete "${farm.name}" and all its saved crop records? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await DatabaseService().deleteFarm(uid, farm.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Farm deleted')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete farm: $e')),
        );
      }
    }
  }
}

class _FarmFormDialog extends StatefulWidget {
  final FarmModel? farm;
  const _FarmFormDialog({this.farm});

  @override
  State<_FarmFormDialog> createState() => _FarmFormDialogState();
}

class _FarmFormDialogState extends State<_FarmFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _location;
  late final TextEditingController _notes;

  String _unit = 'Acre';
  String _soil = 'Loamy';

  final _units = ['Acre', 'Kanal', 'Marla', 'Hectare'];
  final _soils = ['Loamy', 'Clay', 'Sandy', 'Silt', 'Black', 'Other'];

  @override
  void initState() {
    super.initState();
    final farm = widget.farm;
    _name = TextEditingController(text: farm?.name ?? '');
    _area = TextEditingController(
      text: farm == null ? '' : farm.area.toString(),
    );
    _location = TextEditingController(text: farm?.location ?? '');
    _notes = TextEditingController(text: farm?.notes ?? '');

    if (farm != null) {
      _unit = _units.contains(farm.areaUnit) ? farm.areaUnit : 'Acre';
      _soil = _soils.contains(farm.soilType) ? farm.soilType : 'Other';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.farm == null ? 'Add New Farm' : 'Edit Farm'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Farm Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter farm name' : null,
              ),
              TextFormField(
                controller: _area,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Land Area'),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  return n == null || n <= 0 ? 'Enter valid area' : null;
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: _unit,
                decoration: const InputDecoration(labelText: 'Area Unit'),
                items: _units
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => _unit = v ?? 'Acre'),
              ),
              DropdownButtonFormField<String>(
                initialValue: _soil,
                decoration: const InputDecoration(labelText: 'Soil Type'),
                items: _soils
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => _soil = v ?? 'Loamy'),
              ),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(labelText: 'Farm Location'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Enter farm location'
                    : null,
              ),
              TextFormField(
                controller: _notes,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              FarmModel(
                id: widget.farm?.id ?? '',
                name: _name.text.trim(),
                area: double.parse(_area.text.trim()),
                areaUnit: _unit,
                soilType: _soil,
                location: _location.text.trim(),
                notes: _notes.text.trim(),
              ),
            );
          },
          child: const Text('Save Farm'),
        ),
      ],
    );
  }
}

// CROP MANAGEMENT SCREEN

class CropScreen extends StatelessWidget {
  final String farmId;
  final String farmName;

  const CropScreen({
    super.key,
    required this.farmId,
    required this.farmName,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      backgroundColor: farmBackground,
      appBar: AppBar(
        title: Text('$farmName Crops'),
        backgroundColor: farmBackground,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: farmGreen,
        foregroundColor: Colors.white,
        onPressed: () => _openCropForm(context, user.uid),
        icon: const Icon(Icons.add),
        label: const Text('Add Crop'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: DatabaseService().getCrops(user.uid, farmId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Unable to load crops. Check Firestore permissions.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.grass, size: 76, color: farmGreen),
                    const SizedBox(height: 14),
                    const Text(
                      'No crops added yet',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add the crops growing on this farm.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _openCropForm(context, user.uid),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Your First Crop'),
                      style: FilledButton.styleFrom(
                        backgroundColor: farmGreen,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final crop = CropModel.fromMap(doc.data(), doc.id);

              return Card(
                margin: const EdgeInsets.only(bottom: 13),
                elevation: 2,
                shadowColor: farmGreen.withValues(alpha: 0.12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: farmGreen.withValues(alpha: 0.10)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFDDF3E5),
                            child: Icon(Icons.grass, color: farmGreen),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              crop.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _openCropForm(
                                  context,
                                  user.uid,
                                  crop: crop,
                                );
                              } else if (value == 'delete') {
                                _deleteCrop(context, user.uid, crop);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit Crop'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete Crop'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _cropInfo(
                        Icons.square_foot,
                        'Area: ${crop.area} ${crop.areaUnit}',
                      ),
                      _cropInfo(
                        Icons.calendar_today,
                        'Sowing: ${_formatDate(crop.sowingDate)}',
                      ),
                      _cropInfo(
                        Icons.event,
                        'Expected harvest: ${_formatDate(crop.harvestDate)}',
                      ),
                      _cropInfo(Icons.eco, 'Status: ${crop.status}'),
                      if (crop.notes.isNotEmpty)
                        _cropInfo(Icons.notes, 'Notes: ${crop.notes}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _cropInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: farmGreen),
          const SizedBox(width: 9),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Future<void> _openCropForm(
    BuildContext context,
    String uid, {
    CropModel? crop,
  }) async {
    final result = await showDialog<CropModel>(
      context: context,
      builder: (_) => _CropFormDialog(
        farmId: farmId,
        crop: crop,
      ),
    );

    if (result == null) return;

    try {
      final db = DatabaseService();
      if (crop == null) {
        await db.addCrop(uid, farmId, result.toMap());
      } else {
        await db.updateCrop(uid, farmId, crop.id, result.toMap());
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              crop == null ? 'Crop added successfully' : 'Crop updated',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save crop: $e')),
        );
      }
    }
  }

  Future<void> _deleteCrop(
    BuildContext context,
    String uid,
    CropModel crop,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Crop?'),
        content: Text('Do you want to delete "${crop.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await DatabaseService().deleteCrop(uid, farmId, crop.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete crop: $e')),
        );
      }
    }
  }
}

class _CropFormDialog extends StatefulWidget {
  final String farmId;
  final CropModel? crop;

  const _CropFormDialog({
    required this.farmId,
    this.crop,
  });

  @override
  State<_CropFormDialog> createState() => _CropFormDialogState();
}

class _CropFormDialogState extends State<_CropFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _area;
  late final TextEditingController _notes;

  final _cropNames = [
    'Wheat',
    'Rice',
    'Cotton',
    'Sugarcane',
    'Maize',
    'Potato',
    'Vegetables',
    'Other',
  ];

  final _units = ['Acre', 'Kanal', 'Marla', 'Hectare'];
  final _statuses = [
    'Planned',
    'Growing',
    'Ready to Harvest',
    'Harvested',
  ];

  late String _name;
  late String _unit;
  late String _status;
  late DateTime _sowing;
  late DateTime _harvest;

  @override
  void initState() {
    super.initState();
    final crop = widget.crop;

    _name = crop?.name ?? 'Wheat';
    _unit = crop?.areaUnit ?? 'Acre';
    _status = crop?.status ?? 'Planned';
    _sowing = crop?.sowingDate ?? DateTime.now();
    _harvest =
        crop?.harvestDate ?? DateTime.now().add(const Duration(days: 120));

    _area = TextEditingController(
      text: crop == null ? '' : crop.area.toString(),
    );
    _notes = TextEditingController(text: crop?.notes ?? '');
  }

  @override
  void dispose() {
    _area.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isSowing) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: isSowing ? _sowing : _harvest,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selected == null) return;

    setState(() {
      if (isSowing) {
        _sowing = selected;
        if (_harvest.isBefore(_sowing)) {
          _harvest = _sowing.add(const Duration(days: 120));
        }
      } else {
        _harvest = selected;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.crop == null ? 'Add New Crop' : 'Edit Crop'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Crop Name'),
                items: _cropNames
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => _name = v ?? 'Wheat'),
              ),
              TextFormField(
                controller: _area,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Crop Area'),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  return n == null || n <= 0 ? 'Enter valid area' : null;
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: _unit,
                decoration: const InputDecoration(labelText: 'Area Unit'),
                items: _units
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => _unit = v ?? 'Acre'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sowing Date'),
                subtitle: Text(_formatDate(_sowing)),
                trailing: const Icon(Icons.calendar_month),
                onTap: () => _pickDate(true),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Expected Harvest Date'),
                subtitle: Text(_formatDate(_harvest)),
                trailing: const Icon(Icons.event),
                onTap: () => _pickDate(false),
              ),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Crop Status'),
                items: _statuses
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v ?? 'Planned'),
              ),
              TextFormField(
                controller: _notes,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;

            if (_harvest.isBefore(_sowing)) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Harvest date must be after sowing date'),
                ),
              );
              return;
            }

            Navigator.pop(
              context,
              CropModel(
                id: widget.crop?.id ?? '',
                farmId: widget.farmId,
                name: _name,
                area: double.parse(_area.text.trim()),
                areaUnit: _unit,
                sowingDate: _sowing,
                harvestDate: _harvest,
                status: _status,
                notes: _notes.text.trim(),
              ),
            );
          },
          child: const Text('Save Crop'),
        ),
      ],
    );
  }
}

String _formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}
