import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../core/navigation/navigation_helpers.dart';

class CustomSearchBar extends StatefulWidget {
  final String? initialQuery;
  final String? location;
  final Function(String)? onSearch;
  final bool isInteractive;

  const CustomSearchBar({
    super.key,
    this.initialQuery,
    this.location,
    this.onSearch,
    this.isInteractive = true,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  late TextEditingController _controller;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSearch() {
    final query = _controller.text.trim();
    if (query.isNotEmpty) {
      if (widget.onSearch != null) {
        widget.onSearch!(query);
      } else {
        // Navigate to search results
        context.goToSearch(
          query: query,
          location: widget.location ?? 'Current Location',
          type: 'services',
        );
      }
    }
  }

  void _handleTap() {
    if (!widget.isInteractive) {
      // Navigate to full search screen
      context.goToSearch(
        location: widget.location ?? 'Current Location',
        type: 'services',
      );
    } else {
      setState(() {
        _isExpanded = !_isExpanded;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isInteractive) {
      // Static search bar that navigates on tap
      return GestureDetector(
        onTap: _handleTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search,
                color: AppColors.grey,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'All treatments and venues...',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.grey,
                  ),
                ),
              ),
              const Icon(
                Icons.tune,
                color: AppColors.grey,
                size: 20,
              ),
            ],
          ),
        ),
      );
    }

    // Interactive search bar
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search,
            color: AppColors.grey,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Search treatments, venues...',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.grey,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _handleSearch(),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.clear,
                color: AppColors.grey,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _controller.clear();
                });
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 20,
                minHeight: 20,
              ),
            ),
          IconButton(
            icon: const Icon(
              Icons.tune,
              color: AppColors.grey,
              size: 20,
            ),
            onPressed: () {
              // Show filters dialog or navigate with filters
              _handleSearch();
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(
              minWidth: 20,
              minHeight: 20,
            ),
          ),
        ],
      ),
    );
  }
}