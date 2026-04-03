import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../models/scheme_model.dart';
import '../widgets/scheme_card.dart';
import 'details_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';

class StartupDiscoveryScreen extends StatefulWidget {
  final Map<String, dynamic>? userProfile;

  const StartupDiscoveryScreen({
    Key? key,
    this.userProfile,
  }) : super(key: key);

  @override
  State<StartupDiscoveryScreen> createState() => _StartupDiscoveryScreenState();
}

class _StartupDiscoveryScreenState extends State<StartupDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _activeFilter = 'All';
  bool _isLoading = true;
  String? _error;
  List<SchemeModel> _allStartups = [];

  final List<String> _filters = ['All', 'Full Match', 'Ecosystem Match'];

  @override
  void initState() {
    super.initState();
    _fetchStartups();
  }

  Future<void> _fetchStartups() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });
      final results = await ApiService.getStartups();
      setState(() {
        _allStartups = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  List<SchemeModel> get _filtered {
    List<SchemeModel> list = List.from(_allStartups)
      ..sort((a, b) => b.confidenceScore.compareTo(a.confidenceScore));

    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((s) =>
          s.schemeName.toLowerCase().contains(q) ||
          s.benefits.toLowerCase().contains(q) ||
          s.category.any((c) => c.toLowerCase().contains(q))).toList();
    }

    if (_activeFilter == 'Full Match') {
      list = list.where((s) => s.matchType.toLowerCase().contains('full')).toList();
    } else if (_activeFilter == 'Ecosystem Match') {
      list = list.where((s) => s.matchType.toLowerCase().contains('ecosystem')).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildDiscoveryHeader(),
          const SizedBox(height: Spacing.md),
          _buildSearchBar(),
          const SizedBox(height: Spacing.sm),
          _buildFilterChips(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.innovation))
                : _error != null
                    ? _buildErrorState()
                    : _filtered.isEmpty
                        ? _buildEmptyState()
                        : _buildList(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          const Text('Failed to load startup opportunities', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(_error ?? 'Unknown error', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _fetchStartups, child: const Text('Try Again')),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Startup Discovery',
            style: TextStyle(color: AppColors.navy, fontSize: 18, fontWeight: FontWeight.w800),
          ),
          Text(
            'Explore Ecosystem Opportunities',
            style: TextStyle(color: AppColors.innovation.withOpacity(0.8), fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.innovation.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.rocket_launch_rounded, color: AppColors.innovation, size: 20),
        ),
      ],
    );
  }

  Widget _buildDiscoveryHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.innovation, Color(0xFF4F46E5)],
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Startup Discovery Mode is Live!',
              style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text(' LEARN MORE ', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Search grants, loans & incubation...',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.innovation, size: 22),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.innovation.withOpacity(0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.innovation.withOpacity(0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.innovation, width: 2),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final f = _filters[i];
          final active = _activeFilter == f;
          return FilterChip(
            label: Text(f),
            selected: active,
            onSelected: (v) => setState(() => _activeFilter = f),
            backgroundColor: Colors.white,
            selectedColor: AppColors.innovation.withOpacity(0.2),
            labelStyle: TextStyle(
              color: active ? AppColors.innovation : AppColors.textMedium,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: active ? AppColors.innovation : Colors.grey[300]!),
            ),
          );
        },
      ),
    );
  }

  Widget _buildList() {
    final filtered = _filtered;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, i) {
        final scheme = filtered[i];
        return SchemeCard(
          scheme: scheme,
          onViewDetails: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => DetailsScreen(scheme: scheme, userProfile: widget.userProfile)),
            );
          },
          onApplyNow: () {
            final url = Uri.parse(scheme.applicationLink);
            if (scheme.applicationLink.isNotEmpty) {
              launchUrl(url, mode: LaunchMode.externalApplication);
            }
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text('No innovation opportunities found for your search.'),
    );
  }
}
