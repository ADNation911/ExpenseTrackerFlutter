import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class BarChartPoint {
  const BarChartPoint({
    required this.label,
    required this.value,
    this.color = AppThemeColors.pine,
  });

  final String label;
  final double value;
  final Color color;
}

class SpendBarChart extends StatelessWidget {
  const SpendBarChart({
    super.key,
    required this.points,
    this.showValueLabels = false,
    this.height = 164,
  });

  final List<BarChartPoint> points;
  final bool showValueLabels;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxValue = points.isEmpty
        ? 1.0
        : points.map((point) => point.value).reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points
            .map(
              (point) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (showValueLabels) ...[
                        Text(
                          point.value == 0
                              ? '0'
                              : AppFormatters.compactCurrency(point.value),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppThemeColors.ink.withOpacity(0.6),
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                      ],
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0,
                              end: maxValue == 0 ? 0.0 : point.value / maxValue,
                            ),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return FractionallySizedBox(
                                heightFactor:
                                    value == 0 ? 0.0 : value.clamp(0.05, 1.0).toDouble(),
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: point.value == 0
                                        ? AppThemeColors.border
                                        : point.color,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        point.label,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppThemeColors.ink.withOpacity(0.72),
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
