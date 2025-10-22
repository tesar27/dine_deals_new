import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/restaurant_model.dart';
import '../services/mock_data_service.dart';

class SearchState {
  final String query;
  final List<Restaurant> results;
  final bool isLoading;
  final bool isSearching;
  final List<String> filters;

  const SearchState({
    this.query = '',
    this.results = const [],
    this.isLoading = false,
    this.isSearching = false,
    this.filters = const [],
  });

  SearchState copyWith({
    String? query,
    List<Restaurant>? results,
    bool? isLoading,
    bool? isSearching,
    List<String>? filters,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      isSearching: isSearching ?? this.isSearching,
      filters: filters ?? this.filters,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier() : super(const SearchState());

  void startSearch() {
    state = state.copyWith(isSearching: true);
  }

  void stopSearch() {
    state = const SearchState();
  }

  void updateQuery(String query) {
    state = state.copyWith(query: query);
    if (query.isEmpty) {
      state = state.copyWith(results: []);
      return;
    }
    _performSearch(query);
  }

  void _performSearch(String query) {
    state = state.copyWith(isLoading: true);

    // Simulate search delay
    Future.delayed(const Duration(seconds: 1), () {
      final allRestaurants = MockDataService.getMockRestaurants();
      var results =
          allRestaurants.where((restaurant) {
            return restaurant.name.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                restaurant.category.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                restaurant.description.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                restaurant.tags.any(
                  (tag) => tag.toLowerCase().contains(query.toLowerCase()),
                );
          }).toList();

      // Apply filters
      results = _applyFilters(results);

      state = state.copyWith(results: results, isLoading: false);
    });
  }

  void toggleFilter(String filter) {
    final currentFilters = List<String>.from(state.filters);
    if (currentFilters.contains(filter)) {
      currentFilters.remove(filter);
    } else {
      currentFilters.add(filter);
    }

    state = state.copyWith(filters: currentFilters);

    // Re-search with new filters
    if (state.query.isNotEmpty) {
      _performSearch(state.query);
    }
  }

  List<Restaurant> _applyFilters(List<Restaurant> restaurants) {
    var filtered = restaurants;

    for (final filter in state.filters) {
      switch (filter) {
        case 'open':
          filtered = filtered.where((r) => r.isCurrentlyOpen).toList();
          break;
        case 'fast':
          // Fast delivery: less than 30 minutes
          filtered =
              filtered.where((r) {
                final timeStr = r.dynamicDeliveryTime;
                final match = RegExp(r'(\d+)-(\d+)').firstMatch(timeStr);
                if (match != null) {
                  final maxTime = int.parse(match.group(2) ?? '60');
                  return maxTime <= 30;
                }
                return false;
              }).toList();
          break;
        case 'rated':
          filtered = filtered.where((r) => r.rating >= 4.5).toList();
          break;
        case 'free':
          filtered = filtered.where((r) => r.deliveryFee == 0.0).toList();
          break;
        case 'promoted':
          filtered = filtered.where((r) => r.isPromoted).toList();
          break;
      }
    }

    return filtered;
  }
}

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((
  ref,
) {
  return SearchNotifier();
});
