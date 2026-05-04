import 'package:flutter/material.dart';
import 'package:find_app/utils/app_colors.dart';
import 'package:find_app/utils/constants.dart';

class CategoryFilter extends StatefulWidget {
  final ValueChanged<String> onCategorySelected;
  final String selectedCategory;

  const CategoryFilter({
    super.key,
    required this.onCategorySelected,
    this.selectedCategory = 'Tous',
  });

  @override
  State<CategoryFilter> createState() => _CategoryFilterState();
}

class _CategoryFilterState extends State<CategoryFilter> {
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildCategoryChip('Tous', '🔍'),
          ...AppConstants.categories.map(
            (category) => _buildCategoryChip(
              category,
              AppConstants.categoryIcons[category] ?? '📍',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category, String icon) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedCategory = category;
          });
          widget.onCategorySelected(category);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.background,
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Text(
                icon,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(width: 4),
              Text(
                category,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
