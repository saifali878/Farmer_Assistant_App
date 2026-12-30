import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/fertilizer_price_service.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  static const Color green = Color(0xFF1F6B45);
  static const Color lightGreen = Color(0xFFE8F3EB);

  static const List<Map<String, String>> crops = [
    {
      'name': 'Wheat',
      'urdu': 'Gandum',
      'season': 'Rabi Crop',
      'image': 'assets/images/market_wheat.jpg',
      'description': 'Important staple food crop of Pakistan.',
    },
    {
      'name': 'Cotton',
      'urdu': 'Kapas',
      'season': 'Cash Crop',
      'image': 'assets/images/market_cotton.jpg',
      'description': 'Major fibre and cash crop.',
    },
    {
      'name': 'Rice',
      'urdu': 'Chawal',
      'season': 'Kharif Crop',
      'image': 'assets/images/market_rice.jpg',
      'description': 'Important food and export crop.',
    },
    {
      'name': 'Sugarcane',
      'urdu': 'Ganna',
      'season': 'Cash Crop',
      'image': 'assets/images/market_sugarcane.jpg',
      'description': 'Used for sugar and related products.',
    },
    {
      'name': 'Maize',
      'urdu': 'Makai',
      'season': 'Food & Feed',
      'image': 'assets/images/market_maize.jpg',
      'description': 'Used for food, poultry and animal feed.',
    },
    {
      'name': 'Potato',
      'urdu': 'Aloo',
      'season': 'Vegetable',
      'image': 'assets/images/market_potato.jpg',
      'description': 'Popular vegetable and commercial crop.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Agriculture Market',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 850;
          final crossAxisCount = constraints.maxWidth > 1100 ? 3 : 2;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _buildHeader(),
              const SizedBox(height: 25),
              _buildFertilizerPrices(),
              const SizedBox(height: 25),
              const Text(
                'Explore Crops',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF26382E),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Explore the major crops grown in Pakistan',
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: crops.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: isWide ? 1.85 : 0.88,
                ),
                itemBuilder: (context, index) {
                  return _buildCropCard(context, crops[index], isWide);
                },
              ),
              const SizedBox(height: 28),
              const Text(
                'Before Selling Your Crop',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF26382E),
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'A few important things every farmer should check.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              const SizedBox(height: 14),
              _tip(
                Icons.price_check_rounded,
                'Compare market rates',
                'Apni local mandi aur nearby markets se rates compare karein.',
              ),
              _tip(
                Icons.scale_rounded,
                'Check weight and quality',
                'Crop ka weight, moisture aur quality zaroor check karein.',
              ),
              _tip(
                Icons.receipt_long_rounded,
                'Keep transaction records',
                'Quantity, rate, buyer details aur payment ka record rakhein.',
              ),
              _tip(
                Icons.handshake_rounded,
                'Agree payment terms',
                'Crop deliver karne se pehle payment aur transport terms clear karein.',
              ),
              const SizedBox(height: 10),
              _buildMarketNotice(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFertilizerPrices() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fertilizer Market Prices',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Color(0xFF26382E),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Latest rates entered by the market administrator',
          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
        const SizedBox(height: 14),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FertilizerPriceService().watchPrices(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Unable to load fertilizer prices.');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data?.docs ?? [];
            const ids = ['urea', 'dap', 'npk', 'sop', 'mop'];
            const names = {
              'urea': 'Urea',
              'dap': 'DAP',
              'npk': 'NPK',
              'sop': 'SOP',
              'mop': 'MOP',
            };

            final prices = {
              for (final doc in docs) doc.id.toLowerCase(): doc.data(),
            };

            return Column(
              children: ids.map((id) {
                final data = prices[id];
                final price = data?['pricePerBag'];
                final updatedAt = data?['updatedAt'];
                final date = updatedAt is Timestamp
                    ? '${updatedAt.toDate().day}/${updatedAt.toDate().month}/${updatedAt.toDate().year}'
                    : 'Date unavailable';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEAF0EB)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          color: lightGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.grass_rounded,
                          color: green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              names[id]!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              data == null
                                  ? 'Not updated yet'
                                  : '50 kg bag • Updated: $date',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        price is num
                            ? 'Rs. ${price.toStringAsFixed(0)}'
                            : 'Not available',
                        style: const TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
        const Text(
          'Prices are updated by the administrator. Confirm the rate with your local dealer before purchase.',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 11,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF164F36), Color(0xFF39865B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: green.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white,
                  size: 34,
                ),
                const SizedBox(height: 13),
                const Text(
                  'Agriculture Market',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Explore crops, understand the market and make better selling decisions.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.agriculture_rounded,
              color: Colors.white,
              size: 43,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropCard(
    BuildContext context,
    Map<String, String> crop,
    bool isWide,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (dialogContext) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset(
                        crop['image']!,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imageFallback(),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      crop['name']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 21,
                      ),
                    ),
                    Text(
                      '${crop['urdu']} • ${crop['season']}',
                      style: const TextStyle(
                        color: green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      crop['description']!,
                      style: const TextStyle(height: 1.4),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Close'),
                  ),
                ],
              );
            },
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    crop['image']!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imageFallback(),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        crop['season']!,
                        style: const TextStyle(
                          fontSize: 10,
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: isWide ? 3 : 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            crop['name']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF26382E),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            crop['urdu']!,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: green,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: lightGreen,
      alignment: Alignment.center,
      child: const Icon(
        Icons.agriculture_rounded,
        size: 45,
        color: green,
      ),
    );
  }

  Widget _tip(IconData icon, String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFEAF0EB)),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: const BoxDecoration(
              color: lightGreen,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: green, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3E2B9)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Color(0xFF9A6815),
            size: 22,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Market rates abhi live connect nahi hain. Qeemat fasal ki quality, date aur mandi ke mutabiq badalti hai. Sale ka faisla karne se pehle local mandi se current rate confirm karein.',
              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Color(0xFF72521B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
