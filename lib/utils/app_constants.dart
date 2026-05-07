import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../models/itinerary_item_model.dart';
import '../theme/app_theme.dart';

class AppConstants {
  static const String appName = 'Smart Travel Planner';
  static const String appVersion = '1.0.0';

  // Currency options
  static const List<Map<String, String>> currencies = [
    {'symbol': '₹', 'name': 'Indian Rupee', 'code': 'INR'},
    {'symbol': '\$', 'name': 'US Dollar', 'code': 'USD'},
    {'symbol': '€', 'name': 'Euro', 'code': 'EUR'},
    {'symbol': '£', 'name': 'British Pound', 'code': 'GBP'},
    {'symbol': '¥', 'name': 'Japanese Yen', 'code': 'JPY'},
  ];

  // Avatar colors for participants
  static const List<String> avatarColors = [
    '0xFF6C63FF', '0xFF3B82F6', '0xFF10B981', '0xFFFF6B6B',
    '0xFF8B5CF6', '0xFFF59E0B', '0xFF4ECDC4', '0xFFFF8B94',
  ];

  // Expense category metadata
  static Map<String, CategoryMeta> expenseCategoryMeta = {
    ExpenseCategory.food.name: CategoryMeta(
      label: 'Food & Drinks',
      icon: Icons.restaurant_rounded,
      color: AppColors.food,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
      ),
    ),
    ExpenseCategory.transport.name: CategoryMeta(
      label: 'Transport',
      icon: Icons.directions_car_rounded,
      color: AppColors.transport,
      gradient: const LinearGradient(
        colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
      ),
    ),
    ExpenseCategory.accommodation.name: CategoryMeta(
      label: 'Accommodation',
      icon: Icons.hotel_rounded,
      color: AppColors.accommodation,
      gradient: const LinearGradient(
        colors: [Color(0xFFFFE66D), Color(0xFFF7971E)],
      ),
    ),
    ExpenseCategory.activity.name: CategoryMeta(
      label: 'Activities',
      icon: Icons.local_activity_rounded,
      color: AppColors.activity,
      gradient: AppColors.primaryGradient,
    ),
    ExpenseCategory.shopping.name: CategoryMeta(
      label: 'Shopping',
      icon: Icons.shopping_bag_rounded,
      color: AppColors.shopping,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF8B94), Color(0xFFFFC0CB)],
      ),
    ),
    ExpenseCategory.other.name: CategoryMeta(
      label: 'Other',
      icon: Icons.more_horiz_rounded,
      color: AppColors.other,
      gradient: const LinearGradient(
        colors: [Color(0xFF95E1D3), Color(0xFF50C9C3)],
      ),
    ),
  };

  // Itinerary category metadata
  static Map<String, CategoryMeta> itineraryCategoryMeta = {
    ItineraryCategory.sightseeing.name: CategoryMeta(
      label: 'Sightseeing',
      icon: Icons.photo_camera_rounded,
      color: AppColors.primaryStart,
      gradient: AppColors.primaryGradient,
    ),
    ItineraryCategory.food.name: CategoryMeta(
      label: 'Food & Drinks',
      icon: Icons.restaurant_rounded,
      color: AppColors.food,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
      ),
    ),
    ItineraryCategory.transport.name: CategoryMeta(
      label: 'Transport',
      icon: Icons.directions_car_rounded,
      color: AppColors.transport,
      gradient: const LinearGradient(
        colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
      ),
    ),
    ItineraryCategory.accommodation.name: CategoryMeta(
      label: 'Accommodation',
      icon: Icons.hotel_rounded,
      color: AppColors.accommodation,
      gradient: const LinearGradient(
        colors: [Color(0xFFFFE66D), Color(0xFFF7971E)],
      ),
    ),
    ItineraryCategory.activity.name: CategoryMeta(
      label: 'Activity',
      icon: Icons.local_activity_rounded,
      color: AppColors.activity,
      gradient: AppColors.primaryGradient,
    ),
    ItineraryCategory.shopping.name: CategoryMeta(
      label: 'Shopping',
      icon: Icons.shopping_bag_rounded,
      color: AppColors.shopping,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF8B94), Color(0xFFFFC0CB)],
      ),
    ),
    ItineraryCategory.other.name: CategoryMeta(
      label: 'Other',
      icon: Icons.more_horiz_rounded,
      color: AppColors.other,
      gradient: const LinearGradient(
        colors: [Color(0xFF95E1D3), Color(0xFF50C9C3)],
      ),
    ),
  };
}

class CategoryMeta {
  final String label;
  final IconData icon;
  final Color color;
  final LinearGradient gradient;

  const CategoryMeta({
    required this.label,
    required this.icon,
    required this.color,
    required this.gradient,
  });
}
