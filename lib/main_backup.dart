import 'package:flutter/material.dart';

void main() => runApp(const FarmerAssistantApp());

class FarmerAssistantApp extends StatelessWidget {
  const FarmerAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF1F6B45);
    return MaterialApp(
      title: 'Farmer Assistant App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF6F8F5),
        appBarTheme:
            const AppBarTheme(backgroundColor: Color(0xFFF6F8F5), elevation: 0),
        cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18))),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selected = 0;
  final pages = const [
    HomeScreen(),
    FarmScreen(),
    AssistantScreen(),
    MarketScreen(),
    ProfileScreen()
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: IndexedStack(index: selected, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selected,
          onDestinationSelected: (i) => setState(() => selected = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.grass_outlined),
                selectedIcon: Icon(Icons.grass),
                label: 'My Farm'),
            NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome),
                label: 'AI Help'),
            NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Market'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile'),
          ],
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
        Row(children: [
          Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                  color: const Color(0xFFE1F0E6),
                  borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.agriculture,
                  color: Color(0xFF1F6B45), size: 27)),
          const SizedBox(width: 12),
          const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Farmer Assistant',
                    style:
                        TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                Text('Your smart digital farming partner',
                    style: TextStyle(color: Colors.black54, fontSize: 12))
              ])),
          IconButton(
              onPressed: () => _message(
                  context, 'Notifications will be connected in the next step.'),
              icon: const Icon(Icons.notifications_none_rounded)),
        ]),
        const SizedBox(height: 24),
        const Text('Assalam-o-Alaikum!',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const Text('Here is your farm overview for today.',
            style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 18),
        Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF1F6B45), Color(0xFF39895B)]),
                borderRadius: BorderRadius.circular(20)),
            child: const Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Grow smarter every day',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text(
                        'Manage crops, check conditions and plan your next steps.',
                        style: TextStyle(color: Colors.white70, height: 1.35))
                  ])),
              SizedBox(width: 12),
              Icon(Icons.agriculture, color: Colors.white, size: 52)
            ])),
        const SizedBox(height: 20),
        const Text('Farm at a glance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Row(children: [
          Expanded(
              child: _StatCard(
                  icon: Icons.landscape,
                  title: 'Total land',
                  value: '0 acres')),
          SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  icon: Icons.grass, title: 'Active crops', value: '0'))
        ]),
        const SizedBox(height: 20),
        const Text('Quick services',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _QuickTile(
                  icon: Icons.cloud_outlined,
                  title: 'Weather',
                  subtitle: 'Forecast & alerts',
                  onTap: () => _message(context,
                      'Weather API will be connected in the next step.')),
              _QuickTile(
                  icon: Icons.camera_alt_outlined,
                  title: 'Disease scanner',
                  subtitle: 'Check a leaf photo',
                  onTap: () => _message(context,
                      'Disease scanner will be added in the AI module.')),
              _QuickTile(
                  icon: Icons.water_drop_outlined,
                  title: 'Irrigation',
                  subtitle: 'Water requirement',
                  onTap: () => _message(
                      context, 'Irrigation calculator is coming next.')),
              _QuickTile(
                  icon: Icons.calculate_outlined,
                  title: 'Fertilizer',
                  subtitle: 'Calculate quantity',
                  onTap: () => _message(
                      context, 'Fertilizer calculator is coming next.')),
            ]),
        const SizedBox(height: 18),
        const Text('Today’s tip',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Card(
            child: ListTile(
                leading:
                    Icon(Icons.lightbulb_outline, color: Color(0xFF1F6B45)),
                title: Text('Check your fields regularly'),
                subtitle: Text(
                    'Early observation can help identify crop stress and pest problems sooner.'))),
      ]);
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  const _StatCard(
      {required this.icon, required this.title, required this.value});
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: const Color(0xFF1F6B45)),
            const SizedBox(height: 8),
            Text(value,
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            Text(title,
                style: const TextStyle(color: Colors.black54, fontSize: 12))
          ])));
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _QuickTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Card(
      child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
              padding: const EdgeInsets.all(13),
              child: Row(children: [
                Icon(icon, color: const Color(0xFF1F6B45), size: 27),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.black54))
                    ]))
              ]))));
}

class FarmScreen extends StatelessWidget {
  const FarmScreen({super.key});
  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
      icon: Icons.grass,
      title: 'My Farm',
      description: 'Your fields and crop records will be managed here.');
}

class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});
  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
      icon: Icons.auto_awesome,
      title: 'AI Farming Assistant',
      description:
          'Ask questions about crops, pests, soil and farming practices.');
}

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});
  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
      icon: Icons.storefront,
      title: 'Agriculture Market',
      description: 'Crop prices and agriculture marketplace will appear here.');
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => const _PlaceholderPage(
      icon: Icons.person,
      title: 'Farmer Profile',
      description: 'Manage your profile, language and app settings.');
}

class _PlaceholderPage extends StatelessWidget {
  final IconData icon;
  final String title, description;
  const _PlaceholderPage(
      {required this.icon, required this.title, required this.description});
  @override
  Widget build(BuildContext context) => Center(
      child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 62, color: const Color(0xFF1F6B45)),
            const SizedBox(height: 16),
            Text(title,
                style:
                    const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(description,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 18),
            const Chip(label: Text('Module setup in progress'))
          ])));
}

void _message(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
