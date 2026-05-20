import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_typography.dart';
import '../../core/animations/slide_animation.dart';

import '../expenses/providers/expense_provider.dart';
import '../fitness/providers/fitness_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final expenseState = ref.watch(expenseControllerProvider);
    final fitnessState = ref.watch(fitnessControllerProvider);

    final Map<String, double> categorySums = {};
    for (final exp in expenseState.expenses) {
      categorySums[exp.category] =
          (categorySums[exp.category] ?? 0.0) + exp.amount;
    }

    final totalSpent = expenseState.totalSpent;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: const Text("FitCache Analytics"),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.marginMobile,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI Insight Card
            SlideAnimation(
              direction: SlideDirection.topToBottom,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.emeraldSoftBg,
                  borderRadius: AppRadius.lgBorder,
                  border: Border.all(
                    color: AppColors.emeraldPrimary
                        .withOpacity(0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.psychology_rounded,
                      color: AppColors.emeraldPrimary,
                      size: 30,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Smart Wealth & Health Advice",
                            style: AppTypography.labelLg(
                              color: AppColors.emeraldDark,
                            ).copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Great balance today! Your fitness streaks are on track and your spending looks optimized.",
                            style: AppTypography.labelSm(
                              color: AppColors.emeraldDark
                                  .withOpacity(0.85),
                            ).copyWith(height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Weekly Fitness Chart
            SlideAnimation(
              direction: SlideDirection.bottomToTop,
              delay: const Duration(milliseconds: 100),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface
                      : AppColors.lightSurface,
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkOutline
                        : AppColors.lightOutline,
                  ),
                  borderRadius: AppRadius.lgBorder,
                  boxShadow: [
                    isDark
                        ? AppShadows.darkCard
                        : AppShadows.lightCard
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Weekly Burn Analytics",
                      style: AppTypography.labelLg(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      height: 180,
                      child: BarChart(
                        BarChartData(
                          alignment:
                              BarChartAlignment.spaceAround,
                          maxY: 1000,
                          barTouchData:
                              BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget:
                                    (value, meta) {
                                  const days = [
                                    'Mon',
                                    'Tue',
                                    'Wed',
                                    'Thu',
                                    'Fri',
                                    'Sat',
                                    'Sun'
                                  ];

                                  final text =
                                      days[value.toInt()
                                          .clamp(0, 6)];

                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    space: 4,
                                    child: Text(
                                      text,
                                      style: AppTypography
                                          .labelSm(
                                        color: isDark
                                            ? AppColors
                                                .darkTextTertiary
                                            : AppColors
                                                .lightTextTertiary,
                                      ).copyWith(fontSize: 9),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(showTitles: false)),
                          ),
                          gridData:
                              const FlGridData(show: false),
                          borderData:
                              FlBorderData(show: false),
                          barGroups: [
                            _buildBarGroup(0, 320, isDark),
                            _buildBarGroup(1, 450, isDark),
                            _buildBarGroup(2, 600, isDark),
                            _buildBarGroup(3, 200, isDark),
                            _buildBarGroup(4, 550, isDark),
                            _buildBarGroup(
                              5,
                              fitnessState.totalCaloriesToday
                                  .toDouble(),
                              isDark,
                            ),
                            _buildBarGroup(6, 400, isDark),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Expense Breakdown
            SlideAnimation(
              direction: SlideDirection.bottomToTop,
              delay: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface
                      : AppColors.lightSurface,
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkOutline
                        : AppColors.lightOutline,
                  ),
                  borderRadius: AppRadius.lgBorder,
                  boxShadow: [
                    isDark
                        ? AppShadows.darkCard
                        : AppShadows.lightCard
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Spending Breakdown",
                      style: AppTypography.labelLg(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (categorySums.isEmpty)
                      const Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                              "No transactions found."),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: categorySums.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final category =
                              categorySums.keys.elementAt(index);
                          final amount =
                              categorySums[category]!;
                          final ratio = totalSpent > 0
                              ? amount / totalSpent
                              : 0.0;

                          return Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment
                                        .spaceBetween,
                                children: [
                                  Text(category),
                                  Text(
                                    "৳${amount.toStringAsFixed(0)} (${(ratio * 100).toStringAsFixed(0)}%)",
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius:
                                    AppRadius.pillBorder,
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 8,
                                  color:
                                      AppColors.emeraldPrimary,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(
      int x, double y, bool isDark) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: x == 5
              ? AppColors.emeraldPrimary
              : Colors.orange,
          width: 14,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}