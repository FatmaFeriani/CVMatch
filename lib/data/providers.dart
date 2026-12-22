import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_data.dart';
import 'models.dart';

final offersProvider = Provider<List<JobOffer>>((ref) => mockOffers);

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => seedNotifications();

  void add(AppNotification n) => state = [n, ...state];
  void markRead(String id) =>
      state = [for (final n in state) n.id == id ? n.asRead() : n];
  void markAll() => state = [for (final n in state) n.asRead()];
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
        NotificationsNotifier.new);

final unreadProvider = Provider<int>(
    (ref) => ref.watch(notificationsProvider).where((n) => !n.read).length);

class HistoryNotifier extends Notifier<List<HistoryEntry>> {
  @override
  List<HistoryEntry> build() => seedHistory();

  void add(HistoryEntry e) => state = [e, ...state];

  void _set(String id, HistoryEntry Function(HistoryEntry) f) =>
      state = [for (final e in state) e.id == id ? f(e) : e];

  /// Simulates applying to an offer: the status moves forward on timers.
  String apply(JobOffer o, String cvName) {
    final id = 'app_${DateTime.now().microsecondsSinceEpoch}';
    state = [
      HistoryEntry(
        id: id,
        isApplication: true,
        title: o.title,
        company: o.company,
        date: DateTime.now(),
        status: ApplicationStatus.submitted,
      ),
      ...state,
    ];
    Future.delayed(const Duration(milliseconds: 1500), () {
      _set(id, (e) => e.copyWith(status: ApplicationStatus.analyzing));
    });
    Future.delayed(const Duration(milliseconds: 5200), () {
      final m = matchForOffer(o, cvName);
      _set(id, (e) => e.copyWith(
          status: ApplicationStatus.underReview, score: m.score, match: m));
      ref.read(notificationsProvider.notifier).add(AppNotification(
            id: 'n_$id',
            title: 'Your analysis is ready',
            body: '${o.title} at ${o.company}: ${m.score.round()}% match.',
            time: DateTime.now(),
            icon: Icons.insights_rounded,
            color: const Color(0xFF0B8FD1),
          ));
    });
    return id;
  }
}

final historyProvider =
    NotifierProvider<HistoryNotifier, List<HistoryEntry>>(HistoryNotifier.new);

class MatchDraftNotifier extends Notifier<MatchDraft> {
  @override
  MatchDraft build() => const MatchDraft();
  void set(MatchDraft d) => state = d;
}

final matchDraftProvider =
    NotifierProvider<MatchDraftNotifier, MatchDraft>(MatchDraftNotifier.new);

class CurrentMatchNotifier extends Notifier<MatchData?> {
  @override
  MatchData? build() => null;
  void set(MatchData? m) => state = m;
}

final currentMatchProvider =
    NotifierProvider<CurrentMatchNotifier, MatchData?>(CurrentMatchNotifier.new);

class CvListNotifier extends Notifier<List<CvFile>> {
  @override
  List<CvFile> build() => const [
        CvFile('CV_2026.pdf', '214 KB', isDefault: true),
        CvFile('CV_Data_Science.pdf', '188 KB'),
      ];

  void add(CvFile f) => state = [...state, f];
}

final cvListProvider =
    NotifierProvider<CvListNotifier, List<CvFile>>(CvListNotifier.new);
