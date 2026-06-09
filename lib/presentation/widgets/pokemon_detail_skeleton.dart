import 'package:bodytech/presentation/widgets/shimmer_box.dart';
import 'package:flutter/material.dart';

class PokemonDetailSkeleton extends StatelessWidget {
  const PokemonDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const ShimmerBox(
            width: double.infinity,
            height: 340,
            borderRadius: 0,
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const ShimmerBox(width: 180, height: 28, borderRadius: 8),
                const SizedBox(height: 8),
                const ShimmerBox(width: 64, height: 16, borderRadius: 4),
                const SizedBox(height: 16),
                const ShimmerBox(width: 120, height: 28, borderRadius: 14),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ShimmerBox(
                        width: double.infinity,
                        height: 96,
                        borderRadius: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ShimmerBox(
                        width: double.infinity,
                        height: 96,
                        borderRadius: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: ShimmerBox(width: 160, height: 18, borderRadius: 4),
                ),
                const SizedBox(height: 16),
                ...List.generate(
                  6,
                  (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        ShimmerBox(width: 72, height: 12, borderRadius: 4),
                        SizedBox(width: 12),
                        Expanded(
                          child: ShimmerBox(
                            width: double.infinity,
                            height: 8,
                            borderRadius: 4,
                          ),
                        ),
                        SizedBox(width: 12),
                        ShimmerBox(width: 28, height: 12, borderRadius: 4),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: ShimmerBox(width: 180, height: 18, borderRadius: 4),
                ),
                const SizedBox(height: 16),
                ...List.generate(
                  4,
                  (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: ShimmerBox(
                      width: double.infinity,
                      height: 88,
                      borderRadius: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
