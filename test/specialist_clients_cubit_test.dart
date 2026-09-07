// Exercises the clients list against a fake use case, so the pagination,
// debounce and out-of-order guard are proven rather than assumed.
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_day/core/network/api_result.dart';
import 'package:fitness_day/features/specialist/clients/data/models/specialist_client_model.dart';
import 'package:fitness_day/features/specialist/clients/domain/repositories/specialist_clients_repository.dart';
import 'package:fitness_day/features/specialist/clients/domain/usecases/get_specialist_clients_usecase.dart';
import 'package:fitness_day/features/specialist/clients/presentation/manager/specialist_clients_cubit.dart';
import 'package:fitness_day/features/specialist/clients/presentation/manager/specialist_clients_state.dart';

/// Serves synthetic pages and records every call, so a test can assert both
/// what came back and how many requests it took to get there.
class FakeRepo implements SpecialistClientsRepository {
  FakeRepo({this.total = 37, this.delay = Duration.zero, this.delayFor});

  final int total;
  final Duration delay;

  /// Per-search-term delay, used to make an early request finish last.
  final Map<String, Duration>? delayFor;

  final List<Map<String, dynamic>> calls = [];

  @override
  Future<ApiResult<SpecialistClientsListResponseModel>> getSpecialistClients({
    required int page,
    required int limit,
    required String status,
    String? search,
  }) async {
    calls.add({'page': page, 'limit': limit, 'status': status, 'search': search});

    final d = delayFor?[search ?? ''] ?? delay;
    if (d > Duration.zero) await Future<void>.delayed(d);

    final start = (page - 1) * limit;
    final count = (start + limit > total) ? (total - start) : limit;
    final items = <SpecialistClientListItemModel>[];
    for (var i = 0; i < (count < 0 ? 0 : count); i++) {
      items.add(SpecialistClientListItemModel(
        user: SpecialistClientUserMinModel(
          id: '${start + i}',
          name: '${search ?? ''}client-${start + i}',
        ),
      ));
    }
    return Success(SpecialistClientsListResponseModel(
      data: items,
      totalCount: total,
      page: page,
      totalPages: (total / limit).ceil(),
    ));
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  group('pagination', () {
    test('first load asks for 15, not 5', () async {
      final repo = FakeRepo();
      final cubit = SpecialistClientsCubit(GetSpecialistClientsUseCase(repo));

      await cubit.load(status: 'ACTIVE');

      expect(repo.calls.single['limit'], 15);
      expect(repo.calls.single['page'], 1);
      final s = cubit.state as SpecialistClientsSuccess;
      expect(s.clients.length, 15);
      expect(s.totalPages, 3);
      expect(s.hasMore, isTrue);
      await cubit.close();
    });

    test('loadMore appends instead of replacing, and stops at the last page',
        () async {
      final repo = FakeRepo(total: 37);
      final cubit = SpecialistClientsCubit(GetSpecialistClientsUseCase(repo));

      await cubit.load(status: 'ACTIVE');
      await cubit.loadMore();
      expect((cubit.state as SpecialistClientsSuccess).clients.length, 30);

      await cubit.loadMore();
      final s = cubit.state as SpecialistClientsSuccess;
      expect(s.clients.length, 37, reason: 'every client is reachable');
      expect(s.hasMore, isFalse);

      // no page is fetched twice, and none is skipped
      expect(repo.calls.map((c) => c['page']).toList(), [1, 2, 3]);

      // past the end it must not fire again
      await cubit.loadMore();
      expect(repo.calls.length, 3);

      // and the ids are unique — no duplicated rows from the append
      final ids = s.clients.map((c) => c.user?.id).toSet();
      expect(ids.length, 37);
      await cubit.close();
    });

    test('a tab change resets to page 1 rather than appending', () async {
      final repo = FakeRepo();
      final cubit = SpecialistClientsCubit(GetSpecialistClientsUseCase(repo));

      await cubit.load(status: 'ACTIVE');
      await cubit.loadMore();
      await cubit.load(status: 'SUBSCRIPTION_ENDED');

      final s = cubit.state as SpecialistClientsSuccess;
      expect(s.clients.length, 15);
      expect(s.page, 1);
      expect(repo.calls.last['status'], 'SUBSCRIPTION_ENDED');
      await cubit.close();
    });
  });

  group('search', () {
    test('a typing burst fires one request, not one per keystroke', () async {
      final repo = FakeRepo();
      final cubit = SpecialistClientsCubit(GetSpecialistClientsUseCase(repo));
      await cubit.load(status: 'ACTIVE');
      repo.calls.clear();

      for (final q in ['a', 'ah', 'ahm', 'ahme', 'ahmed']) {
        cubit.search(q);
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(repo.calls.length, 1, reason: 'debounced to the last keystroke');
      expect(repo.calls.single['search'], 'ahmed');
      await cubit.close();
    });

    test('the list stays on screen while a search is in flight', () async {
      final repo = FakeRepo(delay: const Duration(milliseconds: 120));
      final cubit = SpecialistClientsCubit(GetSpecialistClientsUseCase(repo));
      await cubit.load(status: 'ACTIVE');

      cubit.search('a');
      final mid = cubit.state;
      expect(mid, isA<SpecialistClientsSuccess>(),
          reason: 'never falls back to a full-screen spinner');
      expect((mid as SpecialistClientsSuccess).isSearching, isTrue);
      expect(mid.clients, isNotEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 700));
      await cubit.close();
    });

    test('a slow earlier response cannot overwrite a newer one', () async {
      // "a" takes 400ms, "ab" takes 20ms — so "a" lands last.
      final repo = FakeRepo(delayFor: {
        'a': const Duration(milliseconds: 400),
        'ab': const Duration(milliseconds: 20),
      });
      final cubit = SpecialistClientsCubit(GetSpecialistClientsUseCase(repo));
      await cubit.load(status: 'ACTIVE');

      cubit.search('a');
      await Future<void>.delayed(const Duration(milliseconds: 380));
      cubit.search('ab');
      await Future<void>.delayed(const Duration(milliseconds: 900));

      final s = cubit.state as SpecialistClientsSuccess;
      expect(s.search, 'ab');
      expect(s.clients.first.user?.name, startsWith('ab'),
          reason: 'the stale "a" response must be dropped');
      await cubit.close();
    });
  });
}
