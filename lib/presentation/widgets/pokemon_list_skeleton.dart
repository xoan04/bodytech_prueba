import 'package:bodytech/presentation/widgets/shimmer_box.dart';
import 'package:flutter/material.dart';

class PokemonListSkeleton extends StatelessWidget {
  const PokemonListSkeleton({this.itemCount = 10, super.key});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.82,
      ),
      itemCount: itemCount,
      itemBuilder: (_, __) => const _GridSkeletonCard(),
    );
  }
}

class _GridSkeletonCard extends StatelessWidget {
  const _GridSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const ShimmerBox(
      width: double.infinity,
      height: double.infinity,
      borderRadius: 24,
    );
  }
}
