import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/trip/trip_card.dart';
import '../../widgets/common/app_widgets.dart';
import '../../services/storage_service.dart';
import '../../services/expense_splitter_service.dart';
import '../trip/create_trip_screen.dart';
import '../trip/trip_detail_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../dashboard/dashboard_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late final AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider);
    final trips = ref.watch(tripsProvider);

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildTripsTab(trips),
          const DashboardScreen(),
          const SearchScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _selectedIndex == 0
          ? _buildFAB()
          : null,
    );
  }

  Widget _buildTripsTab(trips) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar(),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          sliver: trips.isEmpty
              ? SliverFillRemaining(
                  child: EmptyStateWidget(
                    title: 'No Trips Yet',
                    subtitle:
                        'Start planning your first adventure! Tap the + button to create a trip.',
                    icon: Icons.flight_takeoff_rounded,
                    onAction: _navigateToCreateTrip,
                    actionLabel: 'Create Trip',
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final trip = trips[index];
                      final expenses =
                          StorageService.getExpensesForTrip(trip.id);
                      final totalExpenses =
                          ExpenseSplitterService.getTotalExpenses(expenses);

                      return TripCard(
                        trip: trip,
                        totalExpenses: totalExpenses,
                        animationIndex: index,
                        onTap: () => _navigateToTripDetail(trip.id),
                        onDelete: () => _confirmDeleteTrip(trip.id, trip.name),
                      );
                    },
                    childCount: trips.length,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar() {
    final isDark = ref.watch(themeModeProvider);

    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? LinearGradient(
                    colors: [
                      AppColors.darkSurface,
                      AppColors.darkBackground,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : null,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✈️ My Trips',
                            style: Theme.of(context)
                                .textTheme
                                .headlineLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${ref.watch(tripsProvider).length} adventures planned',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // Sync status indicator
                          _buildSyncBadge(),
                          const SizedBox(width: 8),
                          // Theme toggle
                          IconButton(
                            onPressed: () =>
                                ref.read(themeModeProvider.notifier).toggle(),
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: isDark
                                  ? AppColors.darkCard
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSyncBadge() {
    final isSyncing = ref.watch(isSyncingProvider);
    final isOnline = ref.watch(isOnlineProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isOnline ? AppColors.success.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSyncing)
            const SizedBox(
              width: 10, height: 10,
              child: CircularProgressIndicator(
                strokeWidth: 1.5, color: AppColors.success),
            )
          else
            Container(
              width: 6, height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOnline ? AppColors.success : AppColors.error,
              ),
            ),
          const SizedBox(width: 5),
          Text(
            isSyncing ? 'Syncing...' : (isOnline ? 'Online' : 'Offline'),
            style: TextStyle(
              color: isOnline ? AppColors.success : AppColors.error,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final isDark = ref.watch(themeModeProvider);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.luggage_rounded, Icons.luggage_rounded, 'Trips'),
              _buildNavItem(1, Icons.dashboard_rounded, Icons.dashboard_outlined, 'Dashboard'),
              _buildNavItem(2, Icons.search_rounded, Icons.search_rounded, 'Search'),
              _buildNavItem(3, Icons.settings_rounded, Icons.settings_outlined, 'Settings'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isSelected
              ? AppColors.primaryStart.withValues(alpha: 0.12)
              : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: isSelected ? AppColors.primaryStart : AppColors.lightSubtext,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? AppColors.primaryStart : AppColors.lightSubtext,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: _navigateToCreateTrip,
      icon: const Icon(Icons.add_rounded),
      label: const Text('New Trip'),
      backgroundColor: AppColors.primaryStart,
      foregroundColor: Colors.white,
      elevation: 8,
      extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
    ).animate().scale(duration: 300.ms, curve: Curves.elasticOut);
  }

  void _navigateToCreateTrip() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CreateTripScreen()),
    ).then((_) => ref.read(tripsProvider.notifier).refresh());
  }

  void _navigateToTripDetail(String tripId) {
    ref.read(selectedTripIdProvider.notifier).state = tripId;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TripDetailScreen(tripId: tripId)),
    ).then((_) => ref.read(tripsProvider.notifier).refresh());
  }

  Future<void> _confirmDeleteTrip(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Trip'),
        content: Text(
            'Are you sure you want to delete "$name"? This will also delete all expenses and itinerary items.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(tripsProvider.notifier).deleteTrip(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip deleted successfully')),
        );
      }
    }
  }
}
