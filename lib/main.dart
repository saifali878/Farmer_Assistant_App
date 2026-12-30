import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'firebase_options.dart';
import 'services/reminder_service.dart';

import 'screens/auth/login_screen.dart';
import 'screens/farm/farm_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/assistant/assistant_screen.dart';
import 'screens/market/market_screen.dart';
import 'screens/expenses/expense_screen.dart';
import 'screens/weather/weather_screen.dart';
import 'screens/fertilizer/fertilizer_calculator_screen.dart';
import 'screens/reminders/reminder_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      providerWeb: WebDebugProvider(),
    );
  } else if (defaultTargetPlatform == TargetPlatform.android) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? const AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
    );
  }

  if (!kIsWeb) {
    await ReminderService.initialize();
  }

  runApp(const FarmerAssistantApp());
}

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
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F8F5),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return const MainNavigation();
          }

          return const LoginScreen();
        },
      ),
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
    ExpenseScreen(),
    WeatherScreen(),
    FertilizerCalculatorScreen(),
    ReminderScreen(),
    AssistantScreen(),
    MarketScreen(),
    ProfileScreen(),
  ];

  final pageTitles = const [
    'Home',
    'My Farm',
    'Expenses',
    'Weather',
    'Fertilizer Calculator',
    'Reminders',
    'AI Farmer Assistant',
    'Market Prices',
    'Profile',
  ];

  static const bottomPageIndexes = [0, 1, 3, 6];

  int get bottomSelectedIndex {
    final index = bottomPageIndexes.indexOf(selected);
    return index < 0 ? 0 : index;
  }

  void openPage(int pageIndex) {
    setState(() => selected = pageIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitles[selected]),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'More options',
            icon: const Icon(Icons.menu),
            onSelected: openPage,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 2,
                child: ListTile(
                  leading: Icon(Icons.account_balance_wallet_outlined),
                  title: Text('Expenses'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 4,
                child: ListTile(
                  leading: Icon(Icons.calculate_outlined),
                  title: Text('Fertilizer Calculator'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 5,
                child: ListTile(
                  leading: Icon(Icons.notifications_active_outlined),
                  title: Text('Reminders'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 7,
                child: ListTile(
                  leading: Icon(Icons.storefront_outlined),
                  title: Text('Market'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 8,
                child: ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Profile'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: selected,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: bottomSelectedIndex,
        onDestinationSelected: (index) {
          openPage(bottomPageIndexes[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grass_outlined),
            selectedIcon: Icon(Icons.grass),
            label: 'My Farm',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            selectedIcon: Icon(Icons.cloud),
            label: 'Weather',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'AI Help',
          ),
        ],
      ),
    );
  }
}
