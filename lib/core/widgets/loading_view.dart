import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LocationSkeleton extends StatelessWidget {
  const LocationSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[100]!,
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: isDesktop ? _buildGridSkeleton() : _buildListSkeleton(),
      ),
    );
  }

  Widget _buildGridSkeleton() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        childAspectRatio: 0.75,
      ),
      itemCount: 8,
      itemBuilder: (context, index) => _skeletonCard(),
    );
  }

  Widget _buildListSkeleton() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      itemBuilder: (context, index) => _skeletonCard(),
    );
  }

  Widget _skeletonCard() {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 18, width: 140, color: Colors.white),
                const SizedBox(height: 8),
                Container(height: 12, width: 100, color: Colors.white),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(height: 10, width: 40, color: Colors.white),
                    const SizedBox(width: 24),
                    Container(height: 10, width: 60, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 16),
                Container(height: 36, width: double.infinity, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
