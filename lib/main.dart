import 'package:flutter/material.dart';

import 'login_screen.dart';
import 'check_in_screen.dart';
import 'reports_screen.dart';
import 'mechanics_screen.dart';
import 'service_screen.dart';
import 'vehicles_screen.dart';
import 'db_helper.dart';
import 'settings_screen.dart';
void main() {
  // 🔥 FIX DATABASE FACTORY ERROR

  runApp(const ValentinesGarageApp());
}

/* =========================
   APP ROOT
   ========================= */

class ValentinesGarageApp extends StatelessWidget {
  const ValentinesGarageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Valentine's Garage",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

/* =========================
   HOME SCREEN
   ========================= */

class HomeScreen extends StatefulWidget {
  final String role;

  const HomeScreen({
    super.key,
    required this.role,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isOpen = false;
  int selectedIndex = 0;

  late List<Widget> pages;
  late List<String> menuItems;
  late List<IconData> icons;

@override
void initState() {
  super.initState();

  if (widget.role == "admin" || widget.role == "manager") {
    pages = [
      DashboardHome(role: widget.role),
      const CheckInScreen(),
      VehiclesScreen(role: widget.role),
      const ServiceScreen(),
      const MechanicsScreen(),
      const ReportsScreen(),
      SettingsScreen(role: widget.role), // SETTINGS ADDED
    ];

    menuItems = [
      "Dashboard",
      "Check-In",
      "Vehicles",
      "Service",
      "Mechanics",
      "Reports",
      "Settings", // SETTINGS ADDED
    ];

    icons = [
      Icons.dashboard,
      Icons.local_shipping,
      Icons.directions_car,
      Icons.build,
      Icons.people,
      Icons.bar_chart,
      Icons.settings, // SETTINGS ADDED
    ];
  } else {
    // 🔧 Mechanic Access
    pages = [
      DashboardHome(role: widget.role),
      const CheckInScreen(),
      VehiclesScreen(role: widget.role),
      SettingsScreen(role: widget.role), // SETTINGS ADDED
    ];

    menuItems = [
      "Dashboard",
      "Check-In",
      "Vehicles",
      "Settings", // SETTINGS ADDED
    ];

    icons = [
      Icons.dashboard,
      Icons.local_shipping,
      Icons.directions_car,
      Icons.settings, // SETTINGS ADDED
    ];
  }
}

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /* =========================
             MAIN CONTENT
             ========================= */

          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            transform: Matrix4.translationValues(
              isOpen ? 260 : 0,
              0,
              0,
            ),
            child: Column(
              children: [
                SafeArea(
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () {
                          setState(() {
                            isOpen = !isOpen;
                          });
                        },
                      ),
                      Text(
                        menuItems[selectedIndex],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: pages[selectedIndex],
                ),
              ],
            ),
          ),

          /* =========================
             DARK OVERLAY
             ========================= */

          if (isOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    isOpen = false;
                  });
                },
                child: Container(
                  color: Colors.black54,
                ),
              ),
            ),

          /* =========================
             SIDE MENU
             ========================= */

          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            left: isOpen ? 0 : -260,
            top: 0,
            bottom: 0,
            child: Container(
              width: 260,
              color: const Color(0xFF121212),
              child: SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    GestureDetector(
                      onTap: _logout,
                      child: const CircleAvatar(
                        radius: 30,
                        child: Icon(Icons.person),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "${widget.role.toUpperCase()} (Tap to Logout)",
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Divider(),

                    Expanded(
                      child: ListView.builder(
                        itemCount: menuItems.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            leading: Icon(
                              icons[index],
                              color: Colors.white70,
                            ),
                            title: Text(
                              menuItems[index],
                              style: const TextStyle(
                                color: Colors.white70,
                              ),
                            ),
                            selected: selectedIndex == index,
                            selectedTileColor:
                            Colors.deepPurple.withOpacity(0.3),
                            onTap: () {
                              setState(() {
                                selectedIndex = index;
                                isOpen = false;
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* =========================
   DASHBOARD HOME
   ========================= */

class DashboardHome extends StatefulWidget {
  final String role;

  const DashboardHome({
    super.key,
    required this.role,
  });

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  int vehicleCount = 0;
  int serviceCount = 0;
  int reportCount = 0;

  List<Map<String, dynamic>> recentActivity = [];

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    final v = await DBHelper.getVehicleCount();
    final s = await DBHelper.getServiceCount();
    final r = await DBHelper.getReportCount();
    final a = await DBHelper.getRecentActivity();

    setState(() {
      vehicleCount = v;
      serviceCount = s;
      reportCount = r;
      recentActivity = a;
    });
  }

  bool isMechanic() {
    return widget.role == "mechanic";
  }

  void _openPage(Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, animation, __) => page,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(
                begin: 0.9,
                end: 1.0,
              ).animate(animation),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/truck.jpg',
            fit: BoxFit.cover,
          ),
        ),

        Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.70),
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Valentine's Garage",
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  _card(
                    "Vehicles",
                    "$vehicleCount",
                    Icons.local_shipping,
                        () => _openPage(
                      VehiclesScreen(role: widget.role),
                    ),
                  ),

                  const SizedBox(width: 10),

                  _card(
                    "Services",
                    "$serviceCount",
                    Icons.build,
                        () {
                      if (isMechanic()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Access Denied"),
                          ),
                        );
                        return;
                      }

                      _openPage(const ServiceScreen());
                    },
                  ),

                  const SizedBox(width: 10),

                  _card(
                    "Reports",
                    "$reportCount",
                    Icons.bar_chart,
                        () {
                      if (isMechanic()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Access Denied"),
                          ),
                        );
                        return;
                      }

                      _openPage(const ReportsScreen());
                    },
                  ),
                ],
              ),

              const SizedBox(height: 25),

              const Text(
                "Recent Activity",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: recentActivity.isEmpty
                      ? const Center(
                    child: Text("No recent activity"),
                  )
                      : ListView(
                    children: recentActivity.map((item) {
                      return ListTile(
                        leading: Icon(
                          item["type"] == "vehicle"
                              ? Icons.directions_car
                              : Icons.build,
                          color: Colors.white70,
                        ),
                        title: Text(item["title"]),
                        subtitle: Text(item["time"]),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Center(
                child: SizedBox(
                  width: 200,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.local_shipping),
                    label: const Text("Check-In"),
                    onPressed: () {
                      _openPage(const CheckInScreen());
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(15),
                      backgroundColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(
      String title,
      String value,
      IconData icon,
      VoidCallback onTap,
      ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: Colors.deepPurpleAccent,
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
