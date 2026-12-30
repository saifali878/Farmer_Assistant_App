import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const Color _green = Color(0xFF1F6B45);
const Color _darkGreen = Color(0xFF12452F);
const Color _lightGreen = Color(0xFFE5F3E9);
const Color _background = Color(0xFFF3F7F3);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _refreshVersion = 0;

  Future<Map<String, dynamic>> _loadSummary(
    String uid,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> farms,
  ) async {
    double totalAcres = 0;
    int totalCrops = 0;
    int growingCrops = 0;
    final List<Map<String, dynamic>> recentCrops = [];

    for (final farm in farms) {
      final data = farm.data();
      final area = (data['area'] as num?)?.toDouble() ?? 0;
      final unit = (data['areaUnit'] ?? 'Acre').toString();

      switch (unit.toLowerCase()) {
        case 'kanal':
          totalAcres += area / 8;
          break;
        case 'marla':
          totalAcres += area / 160;
          break;
        case 'hectare':
          totalAcres += area * 2.47105;
          break;
        default:
          totalAcres += area;
      }

      final cropSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('farms')
          .doc(farm.id)
          .collection('crops')
          .get();

      for (final cropDoc in cropSnapshot.docs) {
        final crop = cropDoc.data();
        totalCrops++;

        final status = (crop['status'] ?? '').toString().toLowerCase();
        if (status == 'growing') {
          growingCrops++;
        }

        recentCrops.add({
          ...crop,
          'farmName': data['name'] ?? 'My Farm',
          'date': crop['updatedAt'] ?? '',
        });
      }
    }

    recentCrops
        .sort((a, b) => b['date'].toString().compareTo(a['date'].toString()));

    return {
      'farmCount': farms.length,
      'totalAcres': totalAcres,
      'totalCrops': totalCrops,
      'growingCrops': growingCrops,
      'recentCrops': recentCrops.take(4).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please login to view your dashboard.')),
      );
    }

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('farms')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return _errorView();

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _green),
              );
            }

            final farms = snapshot.data?.docs ?? [];

            return FutureBuilder<Map<String, dynamic>>(
              key: ValueKey(_refreshVersion),
              future: _loadSummary(user.uid, farms),
              builder: (context, summarySnapshot) {
                if (summarySnapshot.hasError) return _errorView();

                if (!summarySnapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: _green),
                  );
                }

                final summary = summarySnapshot.data!;
                final recent = summary['recentCrops'] as List;
                final width = MediaQuery.of(context).size.width;
                final isWide = width >= 900;

                return RefreshIndicator(
                  color: _green,
                  onRefresh: () async {
                    setState(() => _refreshVersion++);
                    await Future.delayed(
                      const Duration(milliseconds: 500),
                    );
                  },
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 30 : 18,
                      vertical: 22,
                    ),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1250),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _header(user.email ?? 'Farmer'),
                              const SizedBox(height: 25),
                              const Text(
                                'Assalam-o-Alaikum!',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF20352A),
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Welcome to your smart farming dashboard.',
                                style: TextStyle(color: Colors.black54),
                              ),
                              const SizedBox(height: 20),
                              _heroBanner(),
                              const SizedBox(height: 28),
                              const _SectionTitle(
                                title: 'Your Farm Overview',
                                subtitle:
                                    'Live information from your saved records',
                              ),
                              const SizedBox(height: 14),
                              GridView.count(
                                crossAxisCount: isWide ? 4 : 2,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                childAspectRatio: isWide ? 2.0 : 1.55,
                                children: [
                                  _StatCard(
                                    icon: Icons.agriculture,
                                    title: 'Total Farms',
                                    value: '${summary['farmCount']}',
                                    color: const Color(0xFF287A50),
                                  ),
                                  _StatCard(
                                    icon: Icons.landscape,
                                    title: 'Total Land',
                                    value:
                                        '${(summary['totalAcres'] as double).toStringAsFixed(2)} Acres',
                                    color: const Color(0xFFB07B25),
                                  ),
                                  _StatCard(
                                    icon: Icons.grass,
                                    title: 'Total Crops',
                                    value: '${summary['totalCrops']}',
                                    color: const Color(0xFF3985A5),
                                  ),
                                  _StatCard(
                                    icon: Icons.eco,
                                    title: 'Growing Crops',
                                    value: '${summary['growingCrops']}',
                                    color: const Color(0xFF69934A),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 28),
                              const _SectionTitle(
                                title: 'Farming Services',
                                subtitle:
                                    'Useful tools for your daily farm work',
                              ),
                              const SizedBox(height: 14),
                              GridView.count(
                                crossAxisCount: isWide ? 3 : 1,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 10,
                                childAspectRatio: isWide ? 2.8 : 4.3,
                                children: const [
                                  _ServiceTile(
                                    icon: Icons.water_drop_outlined,
                                    title: 'Irrigation Planning',
                                    imagePath: 'assets/images/irrigation.jpg',
                                    subtitle: 'Plan your crop watering',
                                    color: Color(0xFF287DB5),
                                  ),
                                  _ServiceTile(
                                    icon: Icons.science_outlined,
                                    title: 'Fertilizer Calculator',
                                    imagePath: 'assets/images/fertilizer.jpg',
                                    subtitle: 'Plan fertilizer quantities',
                                    color: Color(0xFF8A6A25),
                                  ),
                                  _ServiceTile(
                                    icon: Icons.health_and_safety_outlined,
                                    title: 'Crop Health',
                                    imagePath: 'assets/images/crop_health.jpg',
                                    subtitle: 'Crop care and protection',
                                    color: Color(0xFF9A5A32),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 28),
                              const _SectionTitle(
                                title: 'Your Recent Crops',
                                subtitle: 'Crops recorded in your farms',
                              ),
                              const SizedBox(height: 14),
                              if (recent.isEmpty)
                                _emptyCrops()
                              else
                                ...recent.map(
                                  (crop) => _RecentCropCard(crop: crop),
                                ),
                              const SizedBox(height: 20),
                              _tipCard(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _header(String email) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _lightGreen,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.agriculture, color: _green, size: 29),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Farmer Assistant',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                'Your smart farming partner',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
        const Icon(Icons.eco, color: _green, size: 27),
      ],
    );
  }

  Widget _heroBanner() {
    return Container(
      height: 190,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.15),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Image.asset(
        'assets/images/farmer_hero_banner.png',
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _emptyCrops() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(Icons.spa_outlined, size: 42, color: Colors.green.shade700),
            const SizedBox(height: 9),
            const Text(
              'No crops recorded yet',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(
              'Add crops in My Farm to see them here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tipCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F2E8),
        borderRadius: BorderRadius.circular(17),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: _green, size: 29),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Farming Tip',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _darkGreen,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Check your crops regularly. Early identification of pests and disease can help protect your harvest.',
                  style: TextStyle(color: Colors.black87, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorView() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Text(
          'Unable to load dashboard data. Please check your internet connection and Firestore permissions.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF20352A),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: color.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20352A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String imagePath;

  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            height: double.infinity,
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color, size: 38),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Icon(Icons.arrow_forward_ios, size: 13, color: color),
          ),
        ],
      ),
    );
  }
}

class _RecentCropCard extends StatelessWidget {
  final Map<String, dynamic> crop;

  const _RecentCropCard({required this.crop});

  @override
  Widget build(BuildContext context) {
    final status = (crop['status'] ?? 'Not specified').toString();

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/images/wheat.jpg',
            width: 48,
            height: 48,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(
          (crop['name'] ?? crop['cropName'] ?? 'Crop').toString(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${crop['farmName']} • $status'),
        trailing: const Icon(Icons.eco, color: _green),
      ),
    );
  }
}
