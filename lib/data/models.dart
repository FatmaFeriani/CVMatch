import 'package:flutter/material.dart';

class SkillMatch {
  const SkillMatch({
    required this.skill,
    this.matchedAs,
    required this.similarity,
    this.levelOk = true,
  });
  final String skill;
  final String? matchedAs;
  final double similarity;
  final bool levelOk;
  bool get isMatched => matchedAs != null;
}

class RecAction {
  const RecAction(this.type, this.title, this.platform, this.duration);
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
    required this.summary,
    required this.date,
  });

  final String id;
  final String offerTitle;
  final String company;
  final String cvName;
  final double score;
  final List<SkillMatch> detail;
  final List<String> missing;
  final List<Recommendation> recommendations;
  final Map<String, double> categories;
  final String summary;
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
    required this.daysAgo,
    required this.description,
    required this.skills,
  });
  final String id;
  final String title;
  final String company;
  final String location;
  final String contract;
  final bool remote;
  final int daysAgo;
  final String description;
  final List<String> skills;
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
  final String id;
  final bool isApplication;
  final String title;
  final String company;
  final DateTime date;
  final double? score;
  final ApplicationStatus? status;
  final MatchData? match;

  HistoryEntry copyWith({ApplicationStatus? status, double? score, MatchData? match}) =>
      HistoryEntry(
        id: id,
        isApplication: isApplication,
        title: title,
        company: company,
        date: date,
        score: score ?? this.score,
        status: status ?? this.status,
        match: match ?? this.match,
      );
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
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final IconData icon;
  final Color color;
  final bool read;

  AppNotification asRead() => AppNotification(
        id: id,
        title: title,
        body: body,
        time: time,
        icon: icon,
        color: color,
        read: true,
      );
}

class CvFile {
  const CvFile(this.name, this.size, {this.isDefault = false});
  final String name;
  final String size;
  final bool isDefault;
}

class MatchDraft {
  const MatchDraft({this.cvName = '', this.title = '', this.company = '', this.text = ''});
  final String cvName;
  final String title;
  final String company;
  final String text;
}
