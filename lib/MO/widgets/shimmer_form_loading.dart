import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LoadingFormShimmer extends StatelessWidget {
  final int itemCount;

  const LoadingFormShimmer({super.key, this.itemCount = 6});

  Widget _buildShimmerRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 20, width: 140, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 20, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildShimmerTab(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Container(height: 20, width: 100, color: Colors.white),
        Container(height: 20, width: 100, color: Colors.white),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark?Color(0xFF2A2A2A):Colors.grey[300]!,
      highlightColor: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(
                itemCount,
                (index) => _buildShimmerRow(context),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: _buildShimmerTab(context),
          ),

          const SizedBox(height: 16),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
