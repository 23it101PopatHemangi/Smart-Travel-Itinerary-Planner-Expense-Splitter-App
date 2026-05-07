import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:intl/intl.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../widgets/common/app_widgets.dart';
import '../../services/expense_splitter_service.dart';
import '../../services/storage_service.dart';
import '../trip/trip_detail_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trips = ref.watch(tripsProvider);

    // Aggregate across all trips
    double totalExpenses = 0;
    int totalParticipants = 0;
    int pendingSettlements = 0;
    Map<String, double> expensesByCategory = {};

    for (final trip in trips) {
      final expenses = StorageService.getExpensesForTrip(trip.id);
      totalExpenses += ExpenseSplitterService.getTotalExpenses(expenses);

      final participants = StorageService.getParticipantsForTrip(trip.id);
      totalParticipants += participants.length;

      final participantNames = {for (final p in participants) p.id: p.name};
      if (participantNames.isNotEmpty) {
        final balances = ExpenseSplitterService.calculateBalances(
          expenses: expenses,
          participantNames: participantNames,
        );
        final settlements = ExpenseSplitterService.calculateSettlements(
          balances: balances,
        );
        pendingSettlements += settlements.length;
      }

      final catMap = ExpenseSplitterService.getExpensesByCategory(expenses);
      catMap.forEach((k, v) {
        expensesByCategory[k] = (expensesByCategory[k] ?? 0) + v;
      });
    }

    final upcomingTrips = trips.where((t) => t.isUpcoming || t.isOngoing).toList();

    if (trips.isEmpty) {
      return const EmptyStateWidget(
        title: 'No Data Yet',
        subtitle: 'Create your first trip to see the dashboard analytics',
        icon: Icons.dashboard_outlined,
      );
    }

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          pinned: true,
          title: const Text('Dashboard 📊'),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Greeting
              _buildGreeting(context),
              const SizedBox(height: 16),

              // Stat cards grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  StatCard(
                    title: 'Total Spent',
                    value: '₹${NumberFormat.compact().format(totalExpenses)}',
                    icon: Icons.account_balance_wallet_rounded,
                    gradient: AppColors.primaryGradient,
                    animationIndex: 0,
                  ),
                  StatCard(
                    title: 'Trips Planned',
                    value: '${trips.length}',
                    icon: Icons.flight_takeoff_rounded,
                    gradient: AppColors.purpleGradient,
                    animationIndex: 1,
                  ),
                  StatCard(
                    title: 'Travelers',
                    value: '$totalParticipants',
                    icon: Icons.people_rounded,
                    gradient: AppColors.blueGradient,
                    animationIndex: 2,
                  ),
                  StatCard(
                    title: 'Pending',
                    value: '$pendingSettlements',
                    icon: Icons.pending_actions_rounded,
                    gradient: pendingSettlements > 0
                        ? AppColors.sunsetGradient
                        : AppColors.greenGradient,
                    subtitle: 'settlements',
                    animationIndex: 3,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Spending by category bar chart
              if (expensesByCategory.isNotEmpty) ...[
                _buildSectionHeader(context, '💰 Spending by Category'),
                const SizedBox(height: 12),
                _buildBarChart(context, expensesByCategory),
                const SizedBox(height: 24),
              ],

              // Upcoming trips section
              if (upcomingTrips.isNotEmpty) ...[
                _buildSectionHeader(context, '🗓️ Active & Upcoming Trips'),
                const SizedBox(height: 12),
                ...upcomingTrips.map((trip) {
                  final expenses = StorageService.getExpensesForTrip(trip.id);
                  final total = ExpenseSplitterService.getTotalExpenses(expenses);

                  return GestureDetector(
                    onTap: () {
                      ref.read(selectedTripIdProvider.notifier).state = trip.id;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TripDetailScreen(tripId: trip.id),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Theme.of(context).cardTheme.color,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48, height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: AppColors.primaryGradient,
                            ),
                            alignment: Alignment.center,
                            child: const Icon(Icons.flight_rounded,
                                color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(trip.name,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                Text(trip.destination,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontSize: 12)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: trip.isOngoing
                                      ? AppColors.success.withValues(alpha: 0.1)
                                      : AppColors.info.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  trip.status,
                                  style: TextStyle(
                                    color: trip.isOngoing
                                        ? AppColors.success
                                        : AppColors.info,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '₹${total.toStringAsFixed(0)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(color: AppColors.primaryStart),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ).animate(delay: const Duration(milliseconds: 100)).fadeIn().slideX(begin: 0.05);
                }),
                const SizedBox(height: 16),
              ],
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    String greeting;
    String emoji;
    if (hour < 12) {
      greeting = 'Good Morning';
      emoji = '☀️';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      emoji = '🌤️';
    } else {
      greeting = 'Good Evening';
      emoji = '🌙';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$emoji $greeting!',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        Text(
          'Here\'s your travel overview',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }

  Widget _buildBarChart(BuildContext context, Map<String, double> byCategory) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = entries.first.value;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).cardTheme.color,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: entries.map((entry) {
          final meta = AppConstants.expenseCategoryMeta[entry.key];
          final pct = maxVal > 0 ? entry.value / maxVal : 0.0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: meta?.color.withValues(alpha: 0.15),
                  ),
                  alignment: Alignment.center,
                  child: Icon(meta?.icon, size: 16, color: meta?.color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            meta?.label ?? entry.key,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500),
                          ),
                          Text(
                            '₹${entry.value.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: meta?.color,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          backgroundColor:
                              meta?.color.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(
                              meta?.color ?? AppColors.primaryStart),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
}
