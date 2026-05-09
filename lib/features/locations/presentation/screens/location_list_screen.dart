import 'package:rick_and_morty_location_explorer/core/widgets/error_view.dart';
import 'package:rick_and_morty_location_explorer/core/widgets/loading_view.dart';
import 'package:rick_and_morty_location_explorer/features/locations/presentation/providers/location_providers.dart';
import 'package:rick_and_morty_location_explorer/features/locations/presentation/widgets/location_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocationListScreen extends ConsumerStatefulWidget {
  const LocationListScreen({super.key});

  @override
  ConsumerState<LocationListScreen> createState() => _LocationListScreenState();
}

class _LocationListScreenState extends ConsumerState<LocationListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    ref.read(locationSearchProvider.notifier).state = LocationSearchState();
  }

  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(locationsProvider);
    final searchState = ref.watch(locationSearchProvider);
    
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Row(
          children: [
            if (isDesktop) _buildSidebar(context),
            Expanded(
              child: Column(
                children: [
                  // 1. Search Bar + Refresh Icon Row
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
                    child: Row(
                      children: [
                        Expanded(child: _buildSearchBarField(ref, searchState)),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.sync, color: Color(0xFF007A33)),
                          onPressed: () => ref.refresh(locationsProvider),
                        ),
                      ],
                    ),
                  ),

                  // 2. Offline Banner
                  locationsAsync.maybeWhen(
                    data: (response) => response.isCache ? _buildOfflineBanner() : const SizedBox.shrink(),
                    orElse: () => const SizedBox.shrink(),
                  ),

                  // 3. Filter Chips
                  Container(
                    color: Colors.white,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: _buildFilterChips(ref, searchState),
                  ),

                  // 4. Main Content Area
                  Expanded(
                    child: locationsAsync.when(
                      data: (response) {
                        if (response.results.isEmpty) {
                          return _buildEmptyState();
                        }
                        
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          itemCount: response.results.length,
                          itemBuilder: (context, index) {
                            return LocationCard(location: response.results[index]);
                          },
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: LocationSkeleton(),
                      ),
                      error: (err, stack) => ErrorView(
                        message: err.toString(),
                        onRetry: () => ref.refresh(locationsProvider),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFB38A),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 16, color: Colors.black87),
          SizedBox(width: 8),
          Text(
            "You're offline — showing cached data",
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBarField(WidgetRef ref, LocationSearchState state) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          ref.read(locationSearchProvider.notifier).state = state.copyWith(name: value, page: 1);
        },
        decoration: const InputDecoration(
          hintText: 'Search locations',
          hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
          prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  Widget _buildFilterChips(WidgetRef ref, LocationSearchState state) {
    final types = ['', 'Planet', 'Microverse', 'Space station'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: types.map((type) {
          final isSelected = state.type == type;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(type.isEmpty ? 'All' : type),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  ref.read(locationSearchProvider.notifier).state = state.copyWith(type: type, page: 1);
                }
              },
              selectedColor: const Color(0xFF007A33),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: const Color(0xFFF1F3F4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.transparent),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundImage: NetworkImage('https://static.wikia.nocookie.net/rickandmorty/images/a/a6/Rick_Sanchez.png'),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rick C-137', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Portal Master', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sidebarItem(Icons.public, 'All Locations', selected: true),
          _sidebarItem(Icons.layers_outlined, 'Dimensions'),
          _sidebarItem(Icons.hub_outlined, 'Microverses'),
          const Spacer(),
          _sidebarItem(Icons.settings_outlined, 'Settings'),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sidebarItem(IconData icon, String label, {bool selected = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF007A33).withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: selected ? const Color(0xFF007A33) : Colors.black87, size: 20),
        title: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF007A33) : Colors.black87,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
        dense: true,
        visualDensity: const VisualDensity(vertical: -2),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No locations found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Try adjusting your search or filters.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _clearFilters,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF007A33)),
              child: const Text('Clear Filters', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
