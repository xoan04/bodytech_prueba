import 'package:bodytech/presentation/widgets/shimmer_box.dart';
import 'package:flutter/material.dart';

class PokemonListSkeleton extends StatelessWidget {
  const PokemonListSkeleton({this.itemCount = 8, super.key});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, __) => const _PokemonListSkeletonTile(),
    );
  }
}

class _PokemonListSkeletonTile extends StatelessWidget {
  const _PokemonListSkeletonTile();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            ShimmerBox(width: 48, height: 48, borderRadius: 24),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 120, height: 16, borderRadius: 4),
                  SizedBox(height: 8),
                  ShimmerBox(width: 48, height: 12, borderRadius: 4),
                ],
              ),
            ),
            const ShimmerBox(width: 24, height: 24, borderRadius: 4),
          ],
        ),
      ),
    );
  }
}
