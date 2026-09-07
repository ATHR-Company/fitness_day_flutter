import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fitness_day/core/network/api_result.dart';
import 'package:fitness_day/features/specialist/clients/data/models/specialist_client_model.dart';
import 'package:fitness_day/features/specialist/clients/domain/usecases/get_specialist_clients_usecase.dart';
import 'specialist_clients_state.dart';
import 'package:fitness_day/core/errors/app_error.dart';

class SpecialistClientsCubit extends Cubit<SpecialistClientsState> {
  final GetSpecialistClientsUseCase _getSpecialistClientsUseCase;

  SpecialistClientsCubit(this._getSpecialistClientsUseCase)
      : super(const SpecialistClientsInitial());

  /// Cards are tall, so a page of 15 fills a couple of screens without making
  /// the first paint wait on a long response.
  static const int _kPageSize = 15;

  /// Long enough that a normal typing burst fires one request, short enough
  /// that results feel immediate once the person pauses.
  static const Duration _kDebounce = Duration(milliseconds: 350);

  /// Sequence guard. Typing "أحمد" quickly puts several requests in flight and
  /// they can come back out of order — an older response must never overwrite
  /// a newer one. Same approach as `ActivityDetailsCubit`.
  int _requestSeq = 0;

  Timer? _debounce;

  String _status = 'ACTIVE';
  String _search = '';

  /// First load, a tab change, or a retry. Shows the full-screen spinner —
  /// this is a deliberate action, so the wait reads as a response to it.
  Future<void> load({String? status, String? search}) {
    _debounce?.cancel();
    if (status != null) _status = status;
    if (search != null) _search = search;
    emit(const SpecialistClientsLoading());
    return _fetchFirstPage();
  }

  /// Called on every keystroke; only the last one in a burst reaches the API.
  /// The list already on screen stays visible while the request is in flight.
  void search(String query) {
    _search = query;
    _debounce?.cancel();

    final current = state;
    if (current is SpecialistClientsSuccess) {
      emit(current.copyWith(isSearching: true));
    }

    _debounce = Timer(_kDebounce, () {
      if (!isClosed) _fetchFirstPage();
    });
  }

  Future<void> _fetchFirstPage() async {
    final int seq = ++_requestSeq;

    final result = await _getSpecialistClientsUseCase(
      page: 1,
      limit: _kPageSize,
      status: _status,
      search: _search.isEmpty ? null : _search,
    );

    // A newer request has already been sent — this answer is for a query the
    // person has since moved on from.
    if (isClosed || seq != _requestSeq) return;

    switch (result) {
      case Success(:final data):
        emit(SpecialistClientsSuccess(
          clients: data.data ?? const <SpecialistClientListItemModel>[],
          status: _status,
          search: _search,
          page: data.page ?? 1,
          totalPages: data.totalPages ?? 1,
          totalCount: data.totalCount ?? (data.data?.length ?? 0),
        ));
      case FailureResult(:final failure):
        emit(SpecialistClientsFailure(
          failure.message,
          error: AppError.from(failure),
        ));
    }
  }

  /// Appends the next page. The list the person is reading stays put — a failed
  /// *next* page is not worth replacing good content with an error screen.
  Future<void> loadMore() async {
    final current = state;
    if (current is! SpecialistClientsSuccess) return;
    if (current.isLoadingMore || current.isSearching || !current.hasMore) return;

    final int seq = ++_requestSeq;
    emit(current.copyWith(isLoadingMore: true));

    final result = await _getSpecialistClientsUseCase(
      page: current.page + 1,
      limit: _kPageSize,
      status: _status,
      search: _search.isEmpty ? null : _search,
    );

    if (isClosed || seq != _requestSeq) return;

    final latest = state;
    if (latest is! SpecialistClientsSuccess) return;

    switch (result) {
      case Success(:final data):
        emit(latest.copyWith(
          clients: [...latest.clients, ...?data.data],
          page: data.page ?? (latest.page + 1),
          totalPages: data.totalPages ?? latest.totalPages,
          totalCount: data.totalCount ?? latest.totalCount,
          isLoadingMore: false,
        ));
      case FailureResult():
        emit(latest.copyWith(isLoadingMore: false));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
