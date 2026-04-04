import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/scheme_model.dart';
import 'home_screen.dart';
import 'chat_screen.dart';
import 'apply_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onTabChange;

  const DashboardScreen({Key? key, this.onTabChange}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Simulator State
  double _income = 640000;
  String _selectedState = 'Maharashtra';
  String _selectedOccupation = 'Agricultural Worker';

  final List<String> _states = [
    'Maharashtra', 'Gujarat', 'Karnataka', 'Delhi', 'Tamil Nadu', 'Uttar Pradesh'
  ];

  final List<String> _occupations = [
    'Agricultural Worker', 'Small Business Owner', 'Student', 'Unemployed', 'Daily Wage Earner'
  ];

  // Formatting currency
  final _currencyFormat = NumberFormat.currency(locale: 'HI', symbol: '₹', decimalDigits: 0);

  // Simulation Logic: Return an arbitrary count based on inputs for demo
  int get _eligibleCount {
    if (_income < 300000) return 24;
    if (_income < 800000) return 12;
    if (_income < 1500000) return 7;
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FDFB),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _buildGreeting(),
            const SizedBox(height: 32),
            _buildSimulatorSection(),
            const SizedBox(height: 32),
            _buildAIAndStartupShortcuts(),
            const SizedBox(height: 32),
            _buildSectionHeader("Top Recommendations"),
            const SizedBox(height: 16),
            _buildRecommendationCard(context),
            const SizedBox(height: 32),
            _buildSectionHeader("Discover by Category"),
            const SizedBox(height: 16),
            _buildCategoryGrid(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leadingWidth: 70,
      leading: const Padding(
        padding: EdgeInsets.only(left: 20),
        child: CircleAvatar(
          backgroundColor: Color(0xFFE2E8F0),
          child: Icon(Icons.person, color: AppColors.navy, size: 20),
        ),
      ),
      title: const Text(
        'SchemeAssist AI',
        style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800, fontSize: 18),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.translate, color: AppColors.primary, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('WELCOME BACK', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textLight, letterSpacing: 1.2)),
        const SizedBox(height: 4),
        Text('Namaste, Arjun!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.teal[900])),
      ],
    );
  }

  Widget _buildSimulatorSection() {
    return Column(
      children: [
        const Text(
          "Simulator",
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF134E4A)),
        ),
        const SizedBox(height: 8),
        const Text(
          "Adjust your profile details to see instant eligibility across government schemes.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: AppColors.textMedium, height: 1.4),
        ),
        const SizedBox(height: 32),
        _buildInputCard(
          label: "Annual Income",
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("₹0", style: TextStyle(fontSize: 12, color: AppColors.textLight)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
                    child: Text(_currencyFormat.format(_income), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF134E4A))),
                  ),
                  const Text("₹25,00,000+", style: TextStyle(fontSize: 12, color: AppColors.textLight)),
                ],
              ),
              Slider(
                value: _income,
                min: 0,
                max: 2500000,
                activeColor: const Color(0xFF0D9488),
                inactiveColor: const Color(0xFFCCFBF1),
                onChanged: (val) => setState(() => _income = val),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildDropdownCard(
          label: "State of Residence",
          icon: Icons.map_outlined,
          value: _selectedState,
          items: _states,
          onChanged: (val) => setState(() => _selectedState = val!),
        ),
        const SizedBox(height: 16),
        _buildDropdownCard(
          label: "Occupation",
          icon: Icons.work_outline_rounded,
          value: _selectedOccupation,
          items: _occupations,
          onChanged: (val) => setState(() => _selectedOccupation = val!),
        ),
        const SizedBox(height: 32),
        _buildEligibilitySummaryCard(),
      ],
    );
  }

  Widget _buildInputCard({required String label, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFFE0F2F1).withOpacity(0.5), borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF134E4A))),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildDropdownCard({required String label, required IconData icon, required String value, required List<String> items, required void Function(String?) onChanged}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF134E4A)),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF134E4A))),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: const Color(0xFFF0FDFB), borderRadius: BorderRadius.circular(12)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF134E4A)),
                items: items.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)))).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEligibilitySummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFFE0F2F1), borderRadius: BorderRadius.circular(40)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "You are\neligible for $_eligibleCount\nschemes",
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF134E4A), height: 1.1),
                    ),
                    const SizedBox(height: 12),
                    const Text("Based on your current simulation profile", style: TextStyle(fontSize: 12, color: AppColors.textMedium)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: const Color(0xFF2DD4BF).withOpacity(0.5), borderRadius: BorderRadius.circular(100)),
                child: const Row(
                  children: [
                    Icon(Icons.verified_rounded, size: 12, color: Color(0xFF0D9488)),
                    SizedBox(width: 6),
                    Text("LIVE SYNC", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF0D9488))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildSampleSchemeItem("PM-Kisan Samman Nidhi", "Direct income support of ₹6,000...", "AGRICULTURE", Icons.agriculture),
          const SizedBox(height: 12),
          _buildSampleSchemeItem("PMEGP Loan Subsidy", "Up to 35% subsidy on business loans...", "BUSINESS", Icons.business),
          const SizedBox(height: 12),
          _buildSampleSchemeItem("E-Shram Health Benefit", "Accidental cover and health insurance...", "WELFARE", Icons.medical_services_rounded),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => widget.onTabChange?.call(1),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF134E4A), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: const Text("View All Detailed Results", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSampleSchemeItem(String title, String subtitle, String category, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: const Color(0xFF134E4A), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF2DD4BF).withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                  child: Text(category, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: Color(0xFF0D9488))),
                ),
                const SizedBox(height: 4),
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textLight), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
        ],
      ),
    );
  }

  Widget _buildAIAndStartupShortcuts() {
    return Column(
      children: [
        _buildFeatureItem(
          icon: Icons.smart_toy_rounded,
          iconColor: const Color(0xFF134E4A),
          title: "AI Assistant",
          subtitle: "Chat with SchemeAssist AI for specialized advice",
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChatScreen(scheme: {}))),
        ),
        const SizedBox(height: 16),
        _buildExploreStartupCard(),
      ],
    );
  }

  Widget _buildFeatureItem({required IconData icon, required Color iconColor, required String title, required String subtitle, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10)]),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: iconColor, size: 24)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navy)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFFCBD5E1)),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreStartupCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: const Color(0xFF0D9488).withOpacity(0.05), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF0D9488).withOpacity(0.1))),
      child: Column(
        children: [
          const Icon(Icons.rocket_launch_rounded, color: Color(0xFF0D9488), size: 32),
          const SizedBox(height: 16),
          const Text("Startup India & Innovation", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 8),
          const Text("Access seed funding, tax exemptions, and mentorship grants.", textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.textMedium)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onTabChange?.call(2),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF134E4A), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text("Explore Startup India", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy)),
        const Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 24),
      ],
    );
  }

  Widget _buildRecommendationCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
      child: Column(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.agriculture, color: Color(0xFF0D9488), size: 32)),
          const SizedBox(height: 16),
          const Text('PM-Kisan Samman Nidhi', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 8),
          const Text('Benefit of ₹6,000 per year for small farmers.', style: TextStyle(fontSize: 13, color: AppColors.textLight)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => ApplyScreen(scheme: SchemeModel(
                  schemeName: "PM-Kisan Nidhi", 
                  eligible: true, 
                  matchType: "Full Match",
                  confidenceScore: 0.95, 
                  matchReason: "Matches your profile and state residency.",
                  benefits: "₹6,000/year", 
                  applicationLink: "https://pmkisan.gov.in/", 
                  documentsRequired: ["Aadhar Card", "Bank Passbook"], 
                  category: ["Agriculture"], 
                ))));
              },
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF134E4A), width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Apply Now', style: TextStyle(color: Color(0xFF134E4A), fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final categories = [
      {'name': 'Agri Tech', 'icon': Icons.agriculture, 'color': Colors.green},
      {'name': 'Education', 'icon': Icons.school, 'color': Colors.blue},
      {'name': 'Health', 'icon': Icons.medical_services, 'color': Colors.red},
      {'name': 'MSME', 'icon': Icons.business, 'color': Colors.orange},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.8, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () => widget.onTabChange?.call(1),
          child: Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFF1F5F9))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(categories[index]['icon'] as IconData, size: 20, color: const Color(0xFF0D9488)),
                const SizedBox(width: 8),
                Text(categories[index]['name'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navy)),
              ],
            ),
          ),
        );
      },
    );
  }
}
