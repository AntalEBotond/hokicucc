import 'package:flutter/material.dart';

class SkeletonPostCard extends StatelessWidget {
  const SkeletonPostCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget box({double h = 14, double w = double.infinity, double r = 8}) => Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.6),
        borderRadius: BorderRadius.circular(r),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const CircleAvatar(radius: 18),
            const SizedBox(width: 10),
            Expanded(child: box(w: double.infinity, h: 16, r: 6)),
            const SizedBox(width: 10),
            box(w: 24, h: 24, r: 6),
          ]),
          const SizedBox(height: 12),
          box(h: 14, w: 220),
          const SizedBox(height: 8),
          box(h: 140, r: 12),
          const SizedBox(height: 8),
          box(h: 12, w: 120),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [box(h: 12, w: 80), box(h: 12, w: 80), box(h: 12, w: 80)],
          ),
        ],
      ),
    );
  }
}
