import 'package:flutter_riverpod/flutter_riverpod.dart';

class Analysis {
  final String id;
  final String cvName;
  final String jobTitle;
  final String company;
  final int score; // 0-100
  final DateTime date;

  const Analysis({
    required this.id,
    required this.cvName,
    required this.jobTitle,
    required this.company,
    required this.score,
    required this.date,
  });
}

/// Mock data. Later: fetch from the FastAPI backend or local storage.
final recentAnalysesProvider = Provider<List<Analysis>>((ref) {
  final now = DateTime.now();
  return [
    Analysis(
      id: '1',
      cvName: 'CV_2026.pdf',
      jobTitle: 'Flutter Developer',
      company: 'Vermeg',
      score: 82,
      date: now.subtract(const Duration(days: 1)),
    ),
    Analysis(
      id: '2',
      cvName: 'CV_2026.pdf',
      jobTitle: 'Backend Engineer (Spring Boot)',
      company: 'Sofrecom',
      score: 64,
      date: now.subtract(const Duration(days: 3)),
    ),
    Analysis(
      id: '3',
      cvName: 'CV_data.pdf',
      jobTitle: 'Data Scientist Intern',
      company: 'Talan',
      score: 41,
      date: now.subtract(const Duration(days: 6)),
    ),
  ];
});
