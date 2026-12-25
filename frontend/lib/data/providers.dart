import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/auth_provider.dart';
import 'api.dart';
import 'models.dart';

/// Id of the signed-in user. Providers that watch it reset on login and logout.
final _userIdProvider = Provider<String?>((ref) => ref.watch(authProvider).id);

/// Newest first. The first CV is the default one.
final cvListProvider = FutureProvider<List<CvFile>>((ref) async {
  if (ref.watch(_userIdProvider) == null) return const [];
  return ref.watch(apiProvider).cvs();
});

final offersProvider = FutureProvider<List<JobOffer>>((ref) async {
  if (ref.watch(_userIdProvider) == null) return const [];
  return ref.watch(apiProvider).offers();
});

final historyProvider = FutureProvider<List<HistoryEntry>>((ref) async {
  if (ref.watch(_userIdProvider) == null) return const [];
  return ref.watch(apiProvider).history();
});

/// Offer id -> match with the default CV. Empty until a CV and an offer exist.
final previewsProvider = FutureProvider<Map<String, MatchData>>((ref) async {
  final cvs = await ref.watch(cvListProvider.future);
  final offers = await ref.watch(offersProvider.future);
  if (cvs.isEmpty || offers.isEmpty) return const {};
  return ref.watch(apiProvider).previews(cvs.first.id);
});

final notificationsProvider = FutureProvider<List<AppNotification>>((
  ref,
) async {
  if (ref.watch(_userIdProvider) == null) return const [];
  return ref.watch(apiProvider).notifications();
});

final unreadProvider = Provider<int>(
  (ref) =>
      ref
          .watch(notificationsProvider)
          .asData
          ?.value
          .where((n) => !n.read)
          .length ??
      0,
);

class MatchDraftNotifier extends Notifier<MatchDraft> {
  @override
  MatchDraft build() {
    ref.watch(_userIdProvider);
    return const MatchDraft();
  }

  void set(MatchDraft d) => state = d;
}

final matchDraftProvider = NotifierProvider<MatchDraftNotifier, MatchDraft>(
  MatchDraftNotifier.new,
);

class CurrentMatchNotifier extends Notifier<MatchData?> {
  @override
  MatchData? build() {
    ref.watch(_userIdProvider);
    return null;
  }

  void set(MatchData? m) => state = m;
}

final currentMatchProvider = NotifierProvider<CurrentMatchNotifier, MatchData?>(
  CurrentMatchNotifier.new,
);
