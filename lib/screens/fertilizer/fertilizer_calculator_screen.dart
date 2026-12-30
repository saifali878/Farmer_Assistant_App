import 'package:flutter/material.dart';
import '../../services/fertilizer_price_service.dart';

class FertilizerCalculatorScreen extends StatefulWidget {
  const FertilizerCalculatorScreen({super.key});

  @override
  State<FertilizerCalculatorScreen> createState() =>
      _FertilizerCalculatorScreenState();
}

class _FertilizerCalculatorScreenState
    extends State<FertilizerCalculatorScreen> {
  static const Color green = Color(0xFF1F6B45);
  static const Color background = Color(0xFFF3F7F2);

  final _formKey = GlobalKey<FormState>();
  final _areaController = TextEditingController();
  final _rateController = TextEditingController();
  final FertilizerPriceService _priceService = FertilizerPriceService();

  final List<String> _crops = [
    'Wheat',
    'Rice',
    'Cotton',
    'Sugarcane',
    'Maize',
    'Potato',
    'Vegetables',
    'Other',
  ];

  final List<String> _fertilizers = [
    'Urea',
    'DAP',
    'NPK',
    'SOP',
    'MOP',
    'Other',
  ];

  final List<String> _units = [
    'Acre',
    'Kanal',
    'Marla',
    'Hectare',
  ];

  String _crop = 'Wheat';
  String _fertilizer = 'Urea';
  String _unit = 'Acre';

  double? _totalKg;
  double? _areaInAcres;
  int? _bagsToBuy;

  double _convertToAcres(double area, String unit) {
    switch (unit) {
      case 'Kanal':
        return area / 8;
      case 'Marla':
        return area / 160;
      case 'Hectare':
        return area * 2.47105;
      case 'Acre':
      default:
        return area;
    }
  }

  void _calculate() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final area = double.parse(_areaController.text.trim());
    final rate = double.parse(_rateController.text.trim());

    final acres = _convertToAcres(area, _unit);
    final total = acres * rate;

    setState(() {
      _areaInAcres = acres;
      _totalKg = total;
      _bagsToBuy = (total / 50).ceil();
    });
  }

  void _reset() {
    setState(() {
      _areaController.clear();
      _rateController.clear();
      _totalKg = null;
      _areaInAcres = null;
      _bagsToBuy = null;
      _crop = 'Wheat';
      _fertilizer = 'Urea';
      _unit = 'Acre';
    });
  }

  Widget _heading(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13, top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20352A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(
    String label,
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: green),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4EAE4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE4EAE4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: green, width: 1.5),
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    required IconData icon,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: _decoration(label, 'Select $label', icon),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(item.toString()),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _resultCard() {
    if (_totalKg == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 22),
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF174D35), Color(0xFF32845A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 9),
              Text(
                'Calculation Result',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Estimated total fertilizer required',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 5),
          Text(
            '${_totalKg!.toStringAsFixed(2)} kg',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 35,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.white30, height: 28),
          _resultRow('Crop', _crop),
          _resultRow('Fertilizer', _fertilizer),
          _resultRow(
            'Land area',
            '${_areaInAcres!.toStringAsFixed(3)} acres',
          ),
          _resultRow(
            'Recommended rate entered',
            '${_rateController.text} kg/acre',
          ),
          _resultRow(
            '50 kg bags to purchase',
            '$_bagsToBuy bags',
          ),
          const SizedBox(height: 8),
          _marketPriceRows(),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Bag quantity is rounded up to the next whole bag. '
              'Actual fertilizer application should follow your soil test '
              'or a qualified agricultural recommendation.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marketPriceRows() {
    final fertilizerId = _fertilizer.toLowerCase();

    if (fertilizerId == 'other') {
      return _resultRow('Market price', 'Not available');
    }

    return StreamBuilder(
      stream: _priceService.watchPrice(fertilizerId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _resultRow('Market price', 'Unable to load');
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return _resultRow('Market price', 'Not updated yet');
        }

        final data = snapshot.data!.data();
        if (data == null) {
          return _resultRow('Market price', 'Not available');
        }

        final price = (data['pricePerBag'] as num?)?.toDouble();
        final bagWeight = (data['bagWeightKg'] as num?)?.toDouble() ?? 50;

        if (price == null || price <= 0 || bagWeight <= 0) {
          return _resultRow('Market price', 'Not available');
        }

        final requiredBags = (_totalKg! / bagWeight).ceil();
        final totalCost = requiredBags * price;

        return Column(
          children: [
            _resultRow(
              'Price per ${bagWeight.toStringAsFixed(0)} kg bag',
              'PKR ${price.toStringAsFixed(0)}',
            ),
            _resultRow(
              'Estimated total cost',
              'PKR ${totalCost.toStringAsFixed(0)}',
            ),
            if (data['updatedAt'] != null)
              _resultRow(
                'Price last updated',
                (data['updatedAt'] as dynamic)
                    .toDate()
                    .toString()
                    .split('.')
                    .first,
              ),
          ],
        );
      },
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _areaController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        title: const Text(
          'Fertilizer Calculator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(17, 8, 17, 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/fertilizer_field.jpg',
                  height: 155,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F0E7),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.calculate_outlined,
                      size: 42,
                      color: green,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Smart Fertilizer Calculator',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF20352A),
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Calculate fertilizer quantity for your land.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _heading(
                'Crop information',
                'Choose the crop you are growing.',
              ),
              _dropdown<String>(
                label: 'Select Crop',
                value: _crop,
                items: _crops,
                icon: Icons.grass,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _crop = value);
                  }
                },
              ),
              const SizedBox(height: 15),
              _dropdown<String>(
                label: 'Fertilizer Type',
                value: _fertilizer,
                items: _fertilizers,
                icon: Icons.eco_outlined,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _fertilizer = value);
                  }
                },
              ),
              _heading(
                'Land details',
                'Enter the area of land where fertilizer is needed.',
              ),
              TextFormField(
                controller: _areaController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoration(
                  'Land Area',
                  'Example: 5',
                  Icons.landscape_outlined,
                ),
                validator: (value) {
                  final number = double.tryParse(value?.trim() ?? '');
                  if (number == null || number <= 0) {
                    return 'Enter a valid area greater than zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              _dropdown<String>(
                label: 'Area Unit',
                value: _unit,
                items: _units,
                icon: Icons.square_foot_outlined,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _unit = value);
                  }
                },
              ),
              _heading(
                'Fertilizer recommendation',
                'Enter the rate from your soil test or agriculture expert.',
              ),
              TextFormField(
                controller: _rateController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoration(
                  'Recommended Rate (kg per acre)',
                  'Example: Enter your confirmed rate',
                  Icons.scale_outlined,
                ),
                validator: (value) {
                  final number = double.tryParse(value?.trim() ?? '');
                  if (number == null || number <= 0) {
                    return 'Enter a valid rate greater than zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 9),
              const Text(
                'Do not guess the recommended rate. It depends on crop, '
                'soil test, nutrient requirements and growth stage.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 23),
              SizedBox(
                height: 53,
                child: FilledButton.icon(
                  onPressed: _calculate,
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.calculate),
                  label: const Text(
                    'Calculate Fertilizer',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              _resultCard(),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Calculator'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: green,
                  side: const BorderSide(color: green),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
