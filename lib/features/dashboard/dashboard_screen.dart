import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_typography.dart';
import '../../core/animations/slide_animation.dart';
import '../../core/animations/staggered_animation.dart';
import '../../core/animations/scale_tap_animation.dart';
import '../../core/widgets/shimmer_loading.dart';

import '../auth/providers/auth_provider.dart';
import '../expenses/providers/expense_provider.dart';
import '../fitness/providers/fitness_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) return "Good morning";
    if (hour < 17) return "Good afternoon";
    return "Good evening";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final authState =
        ref.watch(authControllerProvider);

    final expenseState =
        ref.watch(expenseControllerProvider);

    final fitnessState =
        ref.watch(fitnessControllerProvider);

    final userProfile =
        authState.userProfile;

    final name =
        userProfile?.fullName ??
        "FitCache User";

    if (expenseState.isLoading ||
        fitnessState.isLoading) {
      return Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(
            AppSpacing.marginMobile,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const ShimmerLoader(
                width: 180,
                height: 28,
              ),
              const SizedBox(height: 8),
              const ShimmerLoader(
                width: 120,
                height: 16,
              ),
              const SizedBox(
                height: AppSpacing.lg,
              ),
              Expanded(
                child:
                    ShimmerLoader.bentoMetrics(),
              ),
            ],
          ),
        ),
      );
    }

    final double monthlySpent =
        expenseState.monthlySpent;

    const double budgetLimit = 15000;

    final double budgetRatio =
        (monthlySpent / budgetLimit)
            .clamp(0.0, 1.0);

    final int waterDrank =
        fitnessState.totalWaterToday;

    final int waterTarget =
        userProfile?.dailyWaterTargetMl ??
        3000;

    final double waterRatio =
        (waterDrank / waterTarget)
            .clamp(0.0, 1.0);

    final int caloriesBurned =
        fitnessState.totalCaloriesToday;

    final int activeDays =
        fitnessState.weeklyActiveDaysCount;

    final int weeklyTarget =
        userProfile
                ?.weeklyWorkoutTargetDays ??
            5;

    final recentList =
        expenseState.expenses
            .take(3)
            .toList();

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBg
          : AppColors.lightBg,
      body: SingleChildScrollView(
        physics:
            const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal:
              AppSpacing.marginMobile,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            SlideAnimation(
              direction:
                  SlideDirection.topToBottom,
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        "${_getGreeting()},",
                        style: AppTypography
                            .bodyLg(
                              color: isDark
                                  ? AppColors
                                      .darkTextSecondary
                                  : AppColors
                                      .lightTextSecondary,
                            )
                            .copyWith(
                              height: 1.2,
                            ),
                      ),
                      Text(
                        name,
                        style: AppTypography
                            .headlineLg(
                              color: isDark
                                  ? AppColors
                                      .darkTextPrimary
                                  : AppColors
                                      .lightTextPrimary,
                            )
                            .copyWith(
                              fontWeight:
                                  FontWeight
                                      .w800,
                            ),
                      ),
                    ],
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors
                            .emeraldPrimary,
                        width: 2,
                      ),
                      image: DecorationImage(
                        image: NetworkImage(
                          userProfile
                                  ?.avatarUrl ??
                              'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: AppSpacing.lg,
            ),

            LayoutBuilder(
              builder:
                  (context, constraints) {
                final cardWidth =
                    (constraints.maxWidth -
                            AppSpacing.gutter) /
                        2;

                return Column(
                  children: [
                    _buildSpentBentoCard(
                      context: context,
                      monthlySpent:
                          monthlySpent,
                      budgetLimit:
                          budgetLimit,
                      ratio: budgetRatio,
                      isDark: isDark,
                    ),
                    const SizedBox(
                      height:
                          AppSpacing.gutter,
                    ),
                    Row(
                      children: [
                        _buildWaterBentoCard(
                          width: cardWidth,
                          drank: waterDrank,
                          target:
                              waterTarget,
                          ratio: waterRatio,
                          isDark: isDark,
                          ref: ref,
                        ),
                        const SizedBox(
                          width:
                              AppSpacing
                                  .gutter,
                        ),
                        Column(
                          children: [
                            _buildCalorieBentoCard(
                              width:
                                  cardWidth,
                              burned:
                                  caloriesBurned,
                              isDark: isDark,
                              context:
                                  context,
                            ),
                            const SizedBox(
                              height:
                                  AppSpacing
                                      .gutter,
                            ),
                            _buildStreakBentoCard(
                              width:
                                  cardWidth,
                              active:
                                  activeDays,
                              target:
                                  weeklyTarget,
                              isDark: isDark,
                              context:
                                  context,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),

            const SizedBox(
              height: AppSpacing.lg,
            ),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                Text(
                  "Recent Transactions",
                  style: AppTypography
                      .headlineMd(
                        color: isDark
                            ? AppColors
                                .darkTextPrimary
                            : AppColors
                                .lightTextPrimary,
                      )
                      .copyWith(
                        fontSize: 20,
                      ),
                ),
                ScaleTapAnimation(
                  onTap: () =>
                      context.go('/expenses'),
                  child: Text(
                    "See All",
                    style: AppTypography
                        .labelLg(
                          color: AppColors
                              .emeraldPrimary,
                        ),
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: AppSpacing.sm,
            ),

            if (recentList.isEmpty)
              Container(
                height: 120,
                alignment:
                    Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isDark
                        ? AppColors
                            .darkOutline
                        : AppColors
                            .lightOutline,
                  ),
                  borderRadius:
                      AppRadius.lgBorder,
                ),
                child: Text(
                  "No expense logs found yet.",
                  style:
                      AppTypography.bodyMd(
                    color: isDark
                        ? AppColors
                            .darkTextTertiary
                        : AppColors
                            .lightTextTertiary,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                itemCount:
                    recentList.length,
                separatorBuilder:
                    (_, __) => const SizedBox(
                      height:
                          AppSpacing.sm,
                    ),
                itemBuilder:
                    (context, index) {
                  final expense =
                      recentList[index];

                  return StaggeredAnimation(
                    index: index,
                    child: Container(
                      padding:
                          const EdgeInsets.all(
                        AppSpacing.sm +
                            4,
                      ),
                      decoration:
                          BoxDecoration(
                        color: isDark
                            ? AppColors
                                .darkSurface
                            : AppColors
                                .lightSurface,
                        border: Border.all(
                          color: isDark
                              ? AppColors
                                  .darkOutline
                              : AppColors
                                  .lightOutline,
                        ),
                        borderRadius:
                            AppRadius
                                .lgBorder,
                        boxShadow: [
                          isDark
                              ? AppShadows
                                  .darkCard
                              : AppShadows
                                  .lightCard,
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration:
                                BoxDecoration(
                              color: AppColors
                                  .emeraldPrimary
                                  .withOpacity(
                                0.1,
                              ),
                              borderRadius:
                                  AppRadius
                                      .mdBorder,
                            ),
                            child:
                                const Icon(
                              Icons
                                  .payments_rounded,
                              color: AppColors
                                  .emeraldPrimary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(
                            width:
                                AppSpacing.sm,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                Text(
                                  expense.title,
                                  style: AppTypography
                                      .labelLg(
                                    color: isDark
                                        ? AppColors
                                            .darkTextPrimary
                                        : AppColors
                                            .lightTextPrimary,
                                  ),
                                ),
                                Text(
                                  expense
                                      .category,
                                  style: AppTypography
                                      .labelSm(
                                    color: isDark
                                        ? AppColors
                                            .darkTextTertiary
                                        : AppColors
                                            .lightTextTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "৳${expense.amount.toStringAsFixed(0)}",
                            style: AppTypography
                                .labelLg(
                              color: AppColors
                                  .emeraldPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpentBentoCard({
    required BuildContext context,
    required double monthlySpent,
    required double budgetLimit,
    required double ratio,
    required bool isDark,
  }) {
    return SlideAnimation(
      direction:
          SlideDirection.bottomToTop,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(
          AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurface
              : AppColors.lightSurface,
          border: Border.all(
            color: isDark
                ? AppColors.darkOutline
                : AppColors.lightOutline,
          ),
          borderRadius:
              AppRadius.lgBorder,
          boxShadow: [
            isDark
                ? AppShadows.darkCard
                : AppShadows.lightCard,
          ],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text("Monthly Spend Budget"),
            Text(
              "৳${monthlySpent.toStringAsFixed(0)}",
            ),
            LinearProgressIndicator(
              value: ratio,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterBentoCard({
    required double width,
    required int drank,
    required int target,
    required double ratio,
    required bool isDark,
    required WidgetRef ref,
  }) {
    return Container(
      width: width,
      child: Column(
        children: [
          Text("Water"),
          Text("$drank / $target"),
          LinearProgressIndicator(value: ratio),
          ScaleTapAnimation(
            onTap: () {
              ref
                  .read(
                    fitnessControllerProvider
                        .notifier,
                  )
                  .addWaterIntake(250);
            },
            child: const Text("+250ml"),
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieBentoCard({
    required double width,
    required int burned,
    required bool isDark,
    required BuildContext context,
  }) {
    return Container(
      width: width,
      child: Column(
        children: [
          Text("Calories"),
          Text("$burned"),
        ],
      ),
    );
  }

  Widget _buildStreakBentoCard({
    required double width,
    required int active,
    required int target,
    required bool isDark,
    required BuildContext context,
  }) {
    return Container(
      width: width,
      child: Column(
        children: [
          Text("Streak"),
          Text("$active / $target"),
        ],
      ),
    );
  }
}