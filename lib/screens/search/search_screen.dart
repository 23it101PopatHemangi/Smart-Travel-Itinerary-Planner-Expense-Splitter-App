import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_constants.dart';
import '../../services/storage_service.dart';
import '../../models/expense_model.dart';
import '../../widgets/common/app_widgets.dart';
import '../trip/trip_detail_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trips = ref.watch(tripsProvider);
    final filteredTrips = trips.where((t) {
      final matchesQuery = _query.isEmpty ||
          t.name.toLowerCase().contains(_query.toLowerCase()) ||
          t.destination.toLowerCase().contains(_query.toLowerCase());
      return matchesQuery;
    }).toList();

    final allExpenses = trips.expand((t) {
      return StorageService.getExpensesForTrip(t.id).where((e) {
        final matchesQuery = _query.isEmpty ||
            e.description.toLowerCase().contains(_query.toLowerCase());
        final matchesCategory =
            _selectedCategory == null || e.category == _selectedCategory;
        return matchesQuery && matchesCategory;
      }).map((e) => MapEntry(e, t));
    }).toList();

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('Search 🔍'),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search trips and expenses...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: _selectedCategory == null,
                      onSelected: (_) => setState(() => _selectedCategory = null),
                      selectedColor: AppColors.primaryStart.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primaryStart,
                    ),
                  ),
                  ...ExpenseCategory.values.map((cat) {
                    final meta = AppConstants.expenseCategoryMeta[cat.name];
                    final selected = _selectedCategory == cat.name;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(meta?.label ?? cat.name),
                        selected: selected,
                        onSelected: (_) => setState(() =>
                            _selectedCategory = selected ? null : cat.name),
                        selectedColor: meta?.color.withValues(alpha: 0.15),
                        checkmarkColor: meta?.color,
                        avatar: Icon(meta?.icon, size: 14),
                        labelStyle: TextStyle(
                          color: selected ? meta?.color : null,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          if (filteredTrips.isNotEmpty && _selectedCategory == null) ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Text('🗺️ Trips (${filteredTrips.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _buildTripRow(context, ref, filteredTrips[i], i),
                  childCount: filteredTrips.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],

          if (allExpenses.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Text('💰 Expenses (${allExpenses.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _buildExpenseRow(context, allExpenses[i], i),
                  childCount: allExpenses.length,
                ),
              ),
            ),
          ],

          if (filteredTrips.isEmpty && allExpenses.isEmpty && (_query.isNotEmpty || _selectedCategory != null))
            SliverFillRemaining(
              child: EmptyStateWidget(
                title: 'No Results Found',
                subtitle: 'Try a different search term or remove filters',
                icon: Icons.search_off_rounded,
              ),
            ),

          if (_query.isEmpty && _selectedCategory == null && trips.isEmpty)
            SliverFillRemaining(
              child: EmptyStateWidget(
                title: 'Search Trips & Expenses',
                subtitle: 'Create trips to start searching',
                icon: Icons.search_rounded,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildTripRow(BuildContext context, WidgetRef ref, trip, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        tileColor: Theme.of(context).cardTheme.color,
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.flight_rounded, color: Colors.white),
        ),
        title: Text(trip.name, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(trip.destination, style: Theme.of(context).textTheme.bodyMedium),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: (trip.isOngoing ? AppColors.success : AppColors.info).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(trip.status,
              style: TextStyle(
                color: trip.isOngoing ? AppColors.success : AppColors.info,
                fontSize: 11, fontWeight: FontWeight.w600)),
        ),
        onTap: () {
          ref.read(selectedTripIdProvider.notifier).state = trip.id;
          Navigator.push(context, MaterialPageRoute(
              builder: (_) => TripDetailScreen(tripId: trip.id)));
        },
      ),
    ).animate(delay: Duration(milliseconds: index * 40)).fadeIn().slideX(begin: 0.05);
  }

  Widget _buildExpenseRow(BuildContext context, MapEntry entry, int index) {
    final expense = entry.key as Expense;
    final trip = entry.value;
    final meta = AppConstants.expenseCategoryMeta[expense.category];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        tileColor: Theme.of(context).cardTheme.color,
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(gradient: meta?.gradient, borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.center,
          child: Icon(meta?.icon ?? Icons.receipt_rounded, color: Colors.white, size: 20),
        ),
        title: Text(expense.description, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(trip.name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
        trailing: Text('₹${expense.amount.toStringAsFixed(0)}',
            style: TextStyle(color: meta?.color, fontWeight: FontWeight.w700, fontSize: 15)),
      ),
    ).animate(delay: Duration(milliseconds: index * 40)).fadeIn().slideX(begin: 0.05);
  }
}
