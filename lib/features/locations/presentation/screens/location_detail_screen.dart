import 'package:rick_and_morty_location_explorer/core/widgets/error_view.dart';
import 'package:rick_and_morty_location_explorer/features/locations/data/models/location_model.dart';
import 'package:rick_and_morty_location_explorer/features/residents/presentation/providers/resident_providers.dart';
import 'package:rick_and_morty_location_explorer/features/residents/presentation/widgets/resident_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocationDetailScreen extends ConsumerWidget {
  final LocationModel location;

  const LocationDetailScreen({super.key, required this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final residentsAsync = ref.watch(residentsProvider(location.residents));
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Multiverse Explorer',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync, color: Colors.black, size: 20),
            onPressed: () => ref.refresh(residentsProvider(location.residents)),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isDesktop) _buildDesktopSidebar(),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 48 : 20,
                vertical: 24,
              ),
              child: isDesktop 
                  ? _buildDesktopLayout(residentsAsync, ref) 
                  : _buildMobileLayout(residentsAsync, ref),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar() {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.shade100)),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Row(
              children: [
                Icon(Icons.explore_outlined, color: Color(0xFF007A33)),
                SizedBox(width: 12),
                Text('Explorer Menu', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          _sidebarItem(Icons.public, 'Current Realm', selected: true),
          _sidebarItem(Icons.layers_outlined, 'Dimensions'),
          _sidebarItem(Icons.hub_outlined, 'Microverses'),
          _sidebarItem(Icons.settings_outlined, 'Settings'),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                const CircleAvatar(radius: 16, backgroundImage: NetworkImage('https://static.wikia.nocookie.net/rickandmorty/images/a/a6/Rick_Sanchez.png')),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rick C-137', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Text('Portal Master', style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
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
            fontSize: 13,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          )
        ),
        dense: true,
      ),
    );
  }

  Widget _buildMobileLayout(AsyncValue residentsAsync, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'LOCATION PROFILE',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${location.name} (${location.dimension})',
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.public, size: 14, color: Colors.grey.shade400),
            const SizedBox(width: 4),
            Text(location.type, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(width: 12),
            Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade400),
            const SizedBox(width: 4),
            Text(location.dimension, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.map_outlined, size: 18),
          label: const Text('View Map', style: TextStyle(fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF007A33),
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(120, 40),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 32),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            'https://picsum.photos/seed/${location.id + 100}/800/800',
            height: 320,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 32),
        _buildInfoCard('CREATED DATE', 'November 10, 2017'),
        const SizedBox(height: 16),
        _buildInfoCard('RESIDENTS COUNT', '${location.residents.length} Registered'),
        const SizedBox(height: 16),
        _buildDangerLevelCard(),
        const SizedBox(height: 48),
        _buildResidentsHeader(),
        const SizedBox(height: 24),
        _buildResidentsGrid(residentsAsync, ref, 1),
      ],
    );
  }

  Widget _buildDesktopLayout(AsyncValue residentsAsync, WidgetRef ref) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               const Text(
                'LOCATION PROFILE',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${location.name} (${location.dimension})',
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, letterSpacing: -1),
              ),
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  'https://picsum.photos/seed/${location.id + 100}/800/600',
                  height: 400,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(child: _buildInfoCard('CREATED DATE', 'Nov 10, 2017')),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInfoCard('RESIDENTS', '${location.residents.length} Total')),
                ],
              ),
              const SizedBox(height: 16),
              _buildDangerLevelCard(),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.map_outlined),
                label: const Text('Access Galactic Map'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007A33),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 48),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildResidentsHeader(),
              const SizedBox(height: 32),
              _buildResidentsGrid(residentsAsync, ref, 2),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildDangerLevelCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DANGER LEVEL',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              const Text(
                'High (Class-A)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResidentsHeader() {
    return Row(
      children: [
        const Text(
          'Residents',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        Icon(Icons.filter_list, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 16),
        Icon(Icons.grid_view, size: 20, color: Colors.grey.shade600),
      ],
    );
  }

  Widget _buildResidentsGrid(AsyncValue residentsAsync, WidgetRef ref, int crossAxisCount) {
    return residentsAsync.when(
      data: (residents) {
        if (residents.isEmpty) {
          return const Center(child: Text('No inhabitants found.'));
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 0,
            childAspectRatio: 0.7,
          ),
          itemCount: residents.length,
          itemBuilder: (context, index) {
            return ResidentCard(resident: residents[index]);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF007A33))),
      error: (e, s) => ErrorView(message: 'Failed to load residents', onRetry: () => ref.refresh(residentsProvider(location.residents))),
    );
  }
}
