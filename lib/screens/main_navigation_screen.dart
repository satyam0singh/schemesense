import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/scheme_model.dart';
import 'dashboard_screen.dart';
import 'schemes_result_screen.dart';
import 'startup_discovery_screen.dart';
import 'upload_scheme_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final List<dynamic> schemes;
  final Map<String, dynamic> userProfile;

  const MainNavigationScreen({
    Key? key,
    required this.schemes,
    required this.userProfile,
  }) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 1; // Start on Schemes tab as requested

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    
    final allSchemes = widget.schemes.cast<SchemeModel>();
    
    // Filter schemes based on category for the main Schemes tab
    final generalSchemes = allSchemes.where((s) => 
      !s.category.any((c) => c.toLowerCase().contains('startup'))
    ).toList();

    _screens = [
      DashboardScreen(onTabChange: _onTabChange),
      SchemesResultScreen(
        schemes: generalSchemes,
        userProfile: widget.userProfile,
        isInsideNavbar: true,
        title: 'General Schemes',
      ),
      StartupDiscoveryScreen(
        userProfile: widget.userProfile,
      ),
      const UploadSchemeScreen(),
    ];
  }

  void _onTabChange(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        height: 85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: const Color(0xFF94A3B8),
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          items: [
            _buildNavItem(Icons.explore_rounded, "Discover"),
            _buildNavItem(Icons.verified_user_rounded, "My Schemes"),
            _buildNavItem(Icons.rocket_launch_rounded, "Startups"),
            _buildNavItem(Icons.upload_file_rounded, "Upload"),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(IconData icon, String label) {
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Icon(icon, size: 24),
      ),
      label: label,
    );
  }
}
