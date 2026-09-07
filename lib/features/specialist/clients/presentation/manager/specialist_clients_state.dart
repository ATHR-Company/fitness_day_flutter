import 'package:fitness_day/features/specialist/clients/data/models/specialist_client_model.dart';
import 'package:fitness_day/core/errors/app_error.dart';

sealed class SpecialistClientsState {
  const SpecialistClientsState();
}

class SpecialistClientsInitial extends SpecialistClientsState {
  const SpecialistClientsInitial();
}

class SpecialistClientsLoading extends SpecialistClientsState {
  const SpecialistClientsLoading();
}

class SpecialistClientsSuccess extends SpecialistClientsState {
  /// Every client loaded so far for [status] + [search] — page 1 plus whatever
  /// [loadMore] has appended, not just the newest page.
  final List<SpecialistClientListItemModel> clients;

  /// Which list this is, so the cubit can tell a stale response from a live one.
  final String status;
  final String search;

  final int page;
  final int totalPages;
  final int totalCount;

  /// A next page is on the way; the list stays put and a footer spinner shows.
  final bool isLoadingMore;

  /// A debounced search is in flight. The previous results stay on screen —
  /// replacing them with a full-screen spinner on every keystroke made the
  /// list flicker away under the person typing.
  final bool isSearching;

  const SpecialistClientsSuccess({
    required this.clients,
    required this.status,
    required this.search,
    required this.page,
    required this.totalPages,
    required this.totalCount,
    this.isLoadingMore = false,
    this.isSearching = false,
  });

  bool get hasMore => page < totalPages;

  SpecialistClientsSuccess copyWith({
    List<SpecialistClientListItemModel>? clients,
    String? status,
    String? search,
    int? page,
    int? totalPages,
    int? totalCount,
    bool? isLoadingMore,
    bool? isSearching,
  }) {
    return SpecialistClientsSuccess(
      clients: clients ?? this.clients,
      status: status ?? this.status,
      search: search ?? this.search,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      totalCount: totalCount ?? this.totalCount,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSearching: isSearching ?? this.isSearching,
    );
  }
}

class SpecialistClientsFailure extends SpecialistClientsState {
  final String message;

  /// Typed form of the failure, so the screen can decide between a
  /// full-screen retry and a message. Null on states not yet migrated.
  final AppError? error;

  const SpecialistClientsFailure(this.message, {this.error});
}
