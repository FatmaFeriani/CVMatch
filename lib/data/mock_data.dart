import 'dart:math';

import 'package:flutter/material.dart';

import 'models.dart';

// ---------------------------------------------------------------------------
// Fake "AI" used while there is no backend. Everything here is deterministic
// mock logic so that the UI feels alive.
// ---------------------------------------------------------------------------

const skillCatalog = <String, List<String>>{
  'Backend': ['Java', 'Spring Boot', 'Python', 'Node.js', 'REST APIs', 'SQL', 'PostgreSQL'],
  'Frontend': ['React', 'Flutter', 'Dart', 'TypeScript', 'Angular', 'HTML/CSS'],
  'Data & AI': ['Machine Learning', 'TensorFlow', 'NLP', 'Pandas'],
  'DevOps': ['Docker', 'Kubernetes', 'AWS', 'CI/CD', 'Git', 'Linux'],
  'Soft skills': ['Communication', 'Teamwork', 'Agile'],
};

/// Skills "found" in the user's mock CV.
const cvSkills = <String>{
  'Java', 'Spring Boot', 'Python', 'REST APIs', 'SQL', 'PostgreSQL', 'React',
  'Flutter', 'Dart', 'HTML/CSS', 'Machine Learning', 'Docker', 'Git', 'Linux',
  'Communication', 'Teamwork', 'Agile',
};

const _aliases = <String, String>{
  'java': 'Java',
  'spring': 'Spring Boot',
  'spring boot': 'Spring Boot',
  'python': 'Python',
  'node': 'Node.js',
  'rest api': 'REST APIs',
  'rest apis': 'REST APIs',
  'restful': 'REST APIs',
  'sql': 'SQL',
  'postgres': 'PostgreSQL',
  'postgresql': 'PostgreSQL',
  'react': 'React',
  'flutter': 'Flutter',
  'dart': 'Dart',
  'typescript': 'TypeScript',
  'angular': 'Angular',
  'html': 'HTML/CSS',
  'css': 'HTML/CSS',
  'machine learning': 'Machine Learning',
  'tensorflow': 'TensorFlow',
  'nlp': 'NLP',
  'pandas': 'Pandas',
  'docker': 'Docker',
  'kubernetes': 'Kubernetes',
  'aws': 'AWS',
  'ci/cd': 'CI/CD',
  'git': 'Git',
  'linux': 'Linux',
  'communication': 'Communication',
  'teamwork': 'Teamwork',
  'agile': 'Agile',
};

const _related = <String, String>{
  'TypeScript': 'React',
  'Angular': 'React',
  'Node.js': 'Python',
  'Kubernetes': 'Docker',
  'TensorFlow': 'Machine Learning',
  'NLP': 'Machine Learning',
  'Pandas': 'Python',
  'CI/CD': 'Git',
};

const _padSkills = ['Git', 'REST APIs', 'SQL', 'Docker', 'Communication', 'Teamwork'];

String categoryOf(String skill) {
  for (final e in skillCatalog.entries) {
    if (e.value.contains(skill)) return e.key;
  }
  return 'Other';
}

List<String> detectSkills(String text) {
  final t = ' ${text.toLowerCase()} ';
  final found = <String>[];
  _aliases.forEach((key, skill) {
    final re = RegExp('[^a-z]${RegExp.escape(key)}[^a-z]');
    if (re.hasMatch(t) && !found.contains(skill)) found.add(skill);
  });
  for (final s in _padSkills) {
    if (found.length >= 5) break;
    if (!found.contains(s)) found.add(s);
  }
  return found;
}

int _counter = 0;

MatchData buildMockMatch({
  required String offerTitle,
  required String company,
  required String cvName,
  required String offerText,
  List<String>? skills,
}) {
  final req = skills ?? detectSkills(offerText);
  final rnd = Random(offerText.length * 31 + offerTitle.length);
  final detail = <SkillMatch>[];
  final missing = <String>[];

  for (final s in req) {
    if (cvSkills.contains(s)) {
      detail.add(SkillMatch(
        skill: s,
        matchedAs: s,
        similarity: 0.82 + rnd.nextDouble() * 0.17,
        levelOk: rnd.nextDouble() > 0.2,
      ));
    } else if (_related.containsKey(s) && cvSkills.contains(_related[s])) {
      detail.add(SkillMatch(
        skill: s,
        matchedAs: _related[s],
        similarity: 0.56 + rnd.nextDouble() * 0.12,
        levelOk: false,
      ));
    } else {
      detail.add(SkillMatch(
        skill: s,
        similarity: 0.15 + rnd.nextDouble() * 0.2,
        levelOk: false,
      ));
      missing.add(s);
    }
  }

  var sum = 0.0;
  for (final d in detail) {
    if (d.isMatched) sum += d.similarity * (d.levelOk ? 1 : 0.85);
  }
  var raw = detail.isEmpty ? 0.0 : sum / detail.length * 100;
  if (raw > 100) raw = 100;
  final double score = raw.roundToDouble();

  final cats = <String, List<double>>{};
  for (final d in detail) {
    cats.putIfAbsent(categoryOf(d.skill), () => []).add(d.isMatched ? d.similarity : 0);
  }
  final categories = {
    for (final e in cats.entries)
      e.key: e.value.reduce((a, b) => a + b) / e.value.length,
  };

  // Recommendations: missing skills first, then partial matches.
  final gaps = <SkillMatch>[
    ...detail.where((d) => !d.isMatched),
    ...detail.where((d) => d.isMatched && d.matchedAs != d.skill),
  ];
  const platforms = ['Coursera', 'Udemy', 'freeCodeCamp', 'Pluralsight', 'YouTube'];
  final recs = <Recommendation>[];
  for (var i = 0; i < gaps.length; i++) {
    final g = gaps[i];
    final priority = i < 2 ? 'high' : (i < 4 ? 'medium' : 'low');
    final hours = 6 + (g.skill.length * 3) % 20;
    recs.add(Recommendation(
      skill: g.skill,
      priority: priority,
      reason: g.isMatched
          ? 'Your CV shows ${g.matchedAs}, which is close, but the offer expects hands-on ${g.skill}.'
          : 'The offer asks for ${g.skill}, but it does not appear anywhere in your CV.',
      actions: [
        RecAction('course', '${g.skill}: the complete guide',
            platforms[(g.skill.length + i) % platforms.length], '${hours}h'),
        RecAction('project', 'Build a small project with ${g.skill}', 'GitHub', '1 weekend'),
        if (priority == 'high')
          RecAction('certification', '${g.skill} certification prep', 'Official docs', '2 weeks'),
      ],
    ));
  }

  final summary = score >= 80
      ? 'Your profile covers almost everything this offer asks for. Polish the details and apply with confidence.'
      : score >= 65
          ? 'A solid fit. A few gaps are worth closing before you apply, and they are easy to address.'
          : score >= 50
              ? 'You match the core of the role, but several required skills are missing from your CV.'
              : 'The offer is far from your current profile. Use the learning plan to build towards it.';

  return MatchData(
    id: 'm${_counter++}_${DateTime.now().microsecondsSinceEpoch}',
    offerTitle: offerTitle,
    company: company,
    cvName: cvName,
    score: score,
    detail: detail,
    missing: missing,
    recommendations: recs,
    categories: categories,
    summary: summary,
    date: DateTime.now(),
  );
}

// ---------------------------------------------------------------------------
// Offers
// ---------------------------------------------------------------------------

const mockOffers = <JobOffer>[
  JobOffer(
    id: 'o1',
    title: 'Flutter Mobile Developer',
    company: 'Nexora Labs',
    location: 'Tunis',
    contract: 'Full-time',
    remote: true,
    daysAgo: 2,
    description:
        'Join our product team to build polished cross-platform apps with Flutter and Dart. You will consume REST APIs, ship through CI/CD pipelines and work in an Agile squad.',
    skills: ['Flutter', 'Dart', 'REST APIs', 'Git', 'CI/CD', 'Agile'],
  ),
  JobOffer(
    id: 'o2',
    title: 'Backend Engineer (Spring Boot)',
    company: 'Carthage Soft',
    location: 'Tunis',
    contract: 'Full-time',
    remote: false,
    daysAgo: 4,
    description:
        'Design and maintain microservices in Java and Spring Boot backed by PostgreSQL. Containers with Docker are standard, and Kubernetes experience is a strong plus.',
    skills: ['Java', 'Spring Boot', 'PostgreSQL', 'Docker', 'REST APIs', 'Kubernetes'],
  ),
  JobOffer(
    id: 'o3',
    title: 'Data Science Intern',
    company: 'Datavia',
    location: 'Sfax',
    contract: 'Internship',
    remote: false,
    daysAgo: 1,
    description:
        'Work with our data team on forecasting models using Python, Pandas and Machine Learning. Good SQL skills and a team-first attitude are expected.',
    skills: ['Python', 'Machine Learning', 'Pandas', 'SQL', 'Teamwork'],
  ),
  JobOffer(
    id: 'o4',
    title: 'Full-Stack Developer',
    company: 'Medina Digital',
    location: 'Remote',
    contract: 'Contract',
    remote: true,
    daysAgo: 6,
    description:
        'Build customer-facing dashboards with React and TypeScript on top of a Node.js and SQL stack. You will also containerize services with Docker.',
    skills: ['React', 'TypeScript', 'Node.js', 'SQL', 'Git', 'Docker'],
  ),
  JobOffer(
    id: 'o5',
    title: 'DevOps Engineer',
    company: 'Sahara Cloud',
    location: 'Tunis',
    contract: 'Full-time',
    remote: true,
    daysAgo: 3,
    description:
        'Own our cloud platform on AWS. You will automate delivery with CI/CD, run workloads on Kubernetes and Docker, and keep Linux servers healthy.',
    skills: ['Docker', 'Kubernetes', 'AWS', 'CI/CD', 'Linux', 'Git'],
  ),
  JobOffer(
    id: 'o6',
    title: 'Generative AI Engineer',
    company: 'Oasis AI',
    location: 'Tunis',
    contract: 'Full-time',
    remote: true,
    daysAgo: 5,
    description:
        'Prototype LLM-powered features in Python using NLP techniques, TensorFlow and Machine Learning pipelines, exposed through REST APIs. Clear communication is key.',
    skills: ['Python', 'NLP', 'TensorFlow', 'Machine Learning', 'REST APIs', 'Communication'],
  ),
  JobOffer(
    id: 'o7',
    title: 'Frontend Developer (React)',
    company: 'Pixelia Studio',
    location: 'Sousse',
    contract: 'Freelance',
    remote: true,
    daysAgo: 8,
    description:
        'Craft pixel-perfect interfaces with React, TypeScript and modern HTML and CSS. Collaboration with designers and a teamwork mindset matter a lot.',
    skills: ['React', 'TypeScript', 'HTML/CSS', 'Git', 'Teamwork'],
  ),
  JobOffer(
    id: 'o8',
    title: 'End-of-Study Internship: Mobile & AI',
    company: 'Olive Tech',
    location: 'Tunis',
    contract: 'Internship',
    remote: false,
    daysAgo: 2,
    description:
        'A 6-month project combining a Flutter mobile app with a Python Machine Learning service exposed via REST APIs. Agile methods and strong communication expected.',
    skills: ['Flutter', 'Python', 'Machine Learning', 'REST APIs', 'Agile', 'Communication'],
  ),
];

final _previewCache = <String, int>{};

/// Quick score used on offer cards (no CV upload needed).
int previewScore(JobOffer o) => _previewCache.putIfAbsent(
      o.id,
      () => buildMockMatch(
        offerTitle: o.title,
        company: o.company,
        cvName: 'CV',
        offerText: o.description,
        skills: o.skills,
      ).score.round(),
    );

MatchData matchForOffer(JobOffer o, String cvName) => buildMockMatch(
      offerTitle: o.title,
      company: o.company,
      cvName: cvName,
      offerText: o.description,
      skills: o.skills,
    );

// ---------------------------------------------------------------------------
// Seeds
// ---------------------------------------------------------------------------

List<HistoryEntry> seedHistory() {
  final now = DateTime.now();
  HistoryEntry quick(JobOffer o, int days) {
    final m = matchForOffer(o, 'CV_2026.pdf');
    return HistoryEntry(
      id: 'seed_q_${o.id}',
      isApplication: false,
      title: o.title,
      company: o.company,
      date: now.subtract(Duration(days: days)),
      score: m.score,
      match: m,
    );
  }

  HistoryEntry app(JobOffer o, int days, ApplicationStatus s) {
    final m = matchForOffer(o, 'CV_2026.pdf');
    return HistoryEntry(
      id: 'seed_a_${o.id}',
      isApplication: true,
      title: o.title,
      company: o.company,
      date: now.subtract(Duration(days: days)),
      score: m.score,
      status: s,
      match: m,
    );
  }

  return [
    quick(mockOffers[0], 1),
    app(mockOffers[7], 2, ApplicationStatus.shortlisted),
    quick(mockOffers[1], 4),
    app(mockOffers[2], 6, ApplicationStatus.underReview),
    quick(mockOffers[4], 9),
    app(mockOffers[3], 12, ApplicationStatus.rejected),
  ];
}

List<AppNotification> seedNotifications() {
  final now = DateTime.now();
  return [
    AppNotification(
      id: 'n1',
      title: 'You are shortlisted!',
      body: 'Olive Tech moved your application for the Mobile & AI internship forward.',
      time: now.subtract(const Duration(hours: 3)),
      icon: Icons.celebration_rounded,
      color: const Color(0xFF16B981),
    ),
    AppNotification(
      id: 'n2',
      title: 'New offer matches your skills',
      body: 'Flutter Mobile Developer at Nexora Labs fits your CV at 80%+.',
      time: now.subtract(const Duration(hours: 9)),
      icon: Icons.auto_awesome_rounded,
      color: const Color(0xFF0B8FD1),
    ),
    AppNotification(
      id: 'n3',
      title: 'Tip: quantify your impact',
      body: 'CVs with numbers (users, speed-ups, team size) score higher on average.',
      time: now.subtract(const Duration(days: 1)),
      icon: Icons.lightbulb_rounded,
      color: const Color(0xFFF5A524),
      read: true,
    ),
    AppNotification(
      id: 'n4',
      title: 'Application update',
      body: 'Medina Digital reviewed your application for Full-Stack Developer.',
      time: now.subtract(const Duration(days: 3)),
      icon: Icons.mark_email_read_rounded,
      color: const Color(0xFF7C5CFC),
      read: true,
    ),
  ];
}
