import 'package:bodytech/presentation/widgets/shimmer_box.dart';
import 'package:flutter/material.dart';

class PokemonDetailSkeleton extends StatelessWidget {
  const PokemonDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          ShimmerBox(
            width: 200,
            height: 200,
            borderRadius: 100,
          ),
          const SizedBox(height: 24),
          const ShimmerBox(width: 180, height: 28, borderRadius: 6),
          const SizedBox(height: 8),
          const ShimmerBox(width: 64, height: 16, borderRadius: 4),
          const SizedBox(height: 32),
          ...List.generate(
            3,
            (_) => const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShimmerBox(width: 80, height: 14, borderRadius: 4),
                  ShimmerBox(width: 60, height: 14, borderRadius: 4),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Align(
            alignment: Alignment.centerLeft,
            child: ShimmerBox(width: 140, height: 18, borderRadius: 4),
          ),
          const SizedBox(height: 16),
          ...List.generate(
            6,
            (_) => const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  ShimmerBox(width: 72, height: 12, borderRadius: 4),
                  SizedBox(width: 12),
                  Expanded(
                    child: ShimmerBox(width: double.infinity, height: 8, borderRadius: 4),
                  ),
                  SizedBox(width: 12),
                  ShimmerBox(width: 28, height: 12, borderRadius: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
