import 'package:flutter/material.dart';

class SkillMatch {
  const SkillMatch({
    required this.skill,
    this.matchedAs,
    this.similarity,
    this.levelOk = true,
  });
  factory SkillMatch.fromJson(Map<String, dynamic> j) => SkillMatch(
        skill: j['skill'] as String,
        matchedAs: j['matched_as'] as String?,
        similarity: (j['similarity'] as num?)?.toDouble(),
        levelOk: j['level_ok'] as bool? ?? true,
      );
  final String skill;
  final String? matchedAs;
  /// 0..1, or null when the matching engine gives no per-skill value.
  final double? similarity;
  final bool levelOk;
  bool get isMatched => matchedAs != null;
}

class RecAction {
  const RecAction(this.type, this.title, this.platform, this.duration);
  factory RecAction.fromJson(Map<String, dynamic> j) => RecAction(
        j['type'] as String,
        j['title'] as String,
        j['platform'] as String,
        j['duration'] as String,
      );
  final String type;
  final String title;
  final String platform;
  final String duration;
}

class Recommendation {
  const Recommendation({
    required this.skill,
    required this.priority,
    required this.reason,
    required this.actions,
  });
  factory Recommendation.fromJson(Map<String, dynamic> j) => Recommendation(
        skill: j['skill'] as String,
        priority: j['priority'] as String,
        reason: j['reason'] as String,
        actions: [for (final a in j['actions'] as List) RecAction.fromJson(a)],
      );
  final String skill;
  final String priority; // high | medium | low
  final String reason;
  final List<RecAction> actions;
}

class MatchData {
  const MatchData({
    required this.id,
    required this.offerTitle,
    required this.company,
    required this.cvName,
    required this.score,
    required this.detail,
    required this.missing,
    required this.recommendations,
    required this.categories,
    required this.date,
  });

  /// Used both for saved matches and for previews (which have no id or title).
  factory MatchData.fromJson(Map<String, dynamic> j) => MatchData(
        id: j['id'] as String? ?? '',
        offerTitle: j['title'] as String? ?? '',
        company: j['company'] as String? ?? '',
        cvName: j['cv_name'] as String? ?? '',
        score: (j['score'] as num).toDouble(),
        detail: [for (final d in j['detail'] as List) SkillMatch.fromJson(d)],
        missing: List<String>.from(j['missing'] as List),
        recommendations: [
          for (final r in j['recommendations'] as List) Recommendation.fromJson(r)
        ],
        categories: {
          for (final e in (j['categories'] as Map<String, dynamic>).entries)
            e.key: (e.value as num).toDouble()
        },
        date: DateTime.tryParse(j['created_at'] as String? ?? '')?.toLocal() ??
            DateTime.now(),
      );

  final String id;
  final String offerTitle;
  final String company;
  final String cvName;
  final double score;
  final List<SkillMatch> detail;
  final List<String> missing;
  final List<Recommendation> recommendations;
  final Map<String, double> categories;

  String get summary => score >= 80
      ? 'Your profile covers almost everything this offer asks for.'
      : score >= 65
          ? 'A solid fit. A few gaps are worth closing.'
          : score >= 50
              ? 'You match the core of the role, but some required skills are missing.'
              : 'This offer is still far from your current profile.';
  final DateTime date;

  List<SkillMatch> get matched => detail.where((d) => d.isMatched).toList();
  double get coverage => detail.isEmpty ? 0 : matched.length / detail.length;

  String get verdict => score >= 80
      ? 'Excellent match'
      : score >= 65
          ? 'Strong match'
          : score >= 50
              ? 'Partial match'
              : 'Low match';
}

class JobOffer {
  const JobOffer({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.contract,
    required this.remote,
    required this.createdAt,
    required this.description,
    required this.skills,
    this.mine = false,
  });
  factory JobOffer.fromJson(Map<String, dynamic> j) => JobOffer(
        id: j['id'] as String,
        title: j['title'] as String,
        company: j['company'] as String,
        location: j['location'] as String,
        contract: j['contract'] as String,
        remote: j['remote'] as bool,
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        description: j['description'] as String,
        skills: List<String>.from(j['skills'] as List),
        mine: j['mine'] as bool,
      );
  final String id;
  final String title;
  final String company;
  final String location;
  final String contract;
  final bool remote;
  final DateTime createdAt;
  int get daysAgo => DateTime.now().difference(createdAt).inDays;
  final String description;
  final List<String> skills;

  /// True when the signed-in recruiter posted this offer.
  final bool mine;
}

enum ApplicationStatus { submitted, analyzing, underReview, shortlisted, rejected }

extension ApplicationStatusX on ApplicationStatus {
  String get label {
    switch (this) {
      case ApplicationStatus.submitted:
        return 'Sent';
      case ApplicationStatus.analyzing:
        return 'Analyzing';
      case ApplicationStatus.underReview:
        return 'Under review';
      case ApplicationStatus.shortlisted:
        return 'Shortlisted';
      case ApplicationStatus.rejected:
        return 'Not selected';
    }
  }

  Color get color {
    switch (this) {
      case ApplicationStatus.submitted:
        return const Color(0xFF64748B);
      case ApplicationStatus.analyzing:
        return const Color(0xFF7C5CFC);
      case ApplicationStatus.underReview:
        return const Color(0xFFF5A524);
      case ApplicationStatus.shortlisted:
        return const Color(0xFF16B981);
      case ApplicationStatus.rejected:
        return const Color(0xFFFF6B6B);
    }
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.isApplication,
    required this.title,
    required this.company,
    required this.date,
    this.score,
    this.status,
    this.match,
  });
  factory HistoryEntry.fromJson(Map<String, dynamic> j) {
    final match = MatchData.fromJson(j);
    return HistoryEntry(
      id: match.id,
      isApplication: j['is_application'] as bool,
      title: match.offerTitle,
      company: match.company,
      date: match.date,
      score: match.score,
      status: ApplicationStatus.values.asNameMap()[j['status']],
      match: match,
    );
  }
  final String id;
  final bool isApplication;
  final String title;
  final String company;
  final DateTime date;
  final double? score;
  final ApplicationStatus? status;
  final MatchData? match;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
    this.read = false,
  });
  factory AppNotification.fromJson(Map<String, dynamic> j) {
    final (icon, color) = switch (j['kind']) {
      'application' => (Icons.person_add_rounded, const Color(0xFF7C5CFC)),
      'status' => (Icons.mark_email_read_rounded, const Color(0xFF16B981)),
      _ => (Icons.insights_rounded, const Color(0xFF0B8FD1)),
    };
    return AppNotification(
      id: j['id'] as String,
      title: j['title'] as String,
      body: j['body'] as String,
      time: DateTime.parse(j['created_at'] as String).toLocal(),
      icon: icon,
      color: color,
      read: j['is_read'] as bool,
    );
  }
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final IconData icon;
  final Color color;
  final bool read;
}

class CvFile {
  const CvFile({required this.id, required this.name, required this.bytes});
  factory CvFile.fromJson(Map<String, dynamic> j) => CvFile(
        id: j['id'] as String,
        name: j['name'] as String,
        bytes: j['size'] as int,
      );
  final String id;
  final String name;
  final int bytes;
  String get size => '${(bytes / 1024).ceil()} KB';
}

class MatchDraft {
  const MatchDraft({this.cvId = '', this.title = '', this.company = '', this.text = ''});
  final String cvId;
  final String title;
  final String company;
  final String text;
}

class Applicant {
  const Applicant({
    required this.id,
    required this.name,
    required this.email,
    required this.cvName,
    required this.message,
    required this.score,
    required this.missing,
    required this.status,
  });
  factory Applicant.fromJson(Map<String, dynamic> j) => Applicant(
        id: j['id'] as String,
        name: j['candidate_name'] as String,
        email: j['candidate_email'] as String,
        cvName: j['cv_name'] as String,
        message: j['message'] as String? ?? '',
        score: (j['score'] as num).toDouble(),
        missing: List<String>.from(j['missing'] as List),
        status: ApplicationStatus.values.asNameMap()[j['status']] ??
            ApplicationStatus.underReview,
      );
  final String id;
  final String name;
  final String email;
  final String cvName;
  final String message;
  final double score;
  final List<String> missing;
  final ApplicationStatus status;
}
