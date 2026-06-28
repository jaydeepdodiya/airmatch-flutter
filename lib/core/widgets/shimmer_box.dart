import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';
import '../constants/app_dimensions.dart';

/// Animated shimmer placeholder — drop-in replacement for loading content.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 20,
    this.borderRadius = AppDimensions.radiusSm,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor:
          isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBase,
      highlightColor:
          isDark ? AppColors.shimmerHighlightDark : AppColors.shimmerHighlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: isDark ? AppColors.shimmerBaseDark : AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Full-page shimmer for trip list loading.
class TripListShimmer extends StatelessWidget {
  const TripListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMd,
        vertical: AppDimensions.paddingXs,
      ),
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding:
                const EdgeInsets.only(bottom: AppDimensions.paddingMd),
            child: _TripCardShimmer(),
          ),
        ),
      ),
    );
  }
}

class _TripCardShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingMd),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ShimmerBox(width: 44, height: 44, borderRadius: 12),
              const SizedBox(width: AppDimensions.paddingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(
                      width: MediaQuery.sizeOf(context).width * 0.5,
                      height: 16,
                    ),
                    const SizedBox(height: 8),
                    ShimmerBox(
                      width: MediaQuery.sizeOf(context).width * 0.35,
                      height: 12,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingMd),
          const Row(
            children: [
              ShimmerBox(width: 80, height: 28, borderRadius: 8),
              SizedBox(width: 8),
              ShimmerBox(width: 80, height: 28, borderRadius: 8),
              Spacer(),
              ShimmerBox(width: 100, height: 36, borderRadius: 8),
            ],
          ),
        ],
      ),
    );
  }
}
