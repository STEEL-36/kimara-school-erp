/// Authentic Tanzania NECTA grading, point calculation, and division rules
/// (distinct from internal school exam grading schemes).
class NectaEvaluation {
  const NectaEvaluation({
    required this.examLevel,
    required this.points,
    required this.division,
    required this.passed,
    required this.subjectPoints,
  });

  final String examLevel;
  final int points;
  final String division;
  final bool passed;
  final Map<String, int> subjectPoints;
}

class NectaGradingEngine {
  static const supportedLevels = ['SFNA', 'PSLE', 'FTNA', 'CSEE', 'ACSEE'];

  /// Converts a raw percentage score (0-100) into an official NECTA letter grade.
  static String gradeFromScore(String examLevel, double score) {
    final lvl = examLevel.trim().toUpperCase();
    if (lvl == 'ACSEE') {
      if (score >= 80) return 'A';
      if (score >= 70) return 'B';
      if (score >= 60) return 'C';
      if (score >= 50) return 'D';
      if (score >= 40) return 'E';
      if (score >= 35) return 'S';
      return 'F';
    }
    if (lvl == 'PSLE' || lvl == 'SFNA') {
      if (score >= 81) return 'A';
      if (score >= 61) return 'B';
      if (score >= 41) return 'C';
      if (score >= 21) return 'D';
      return 'E';
    }
    // CSEE / FTNA O-Level scale
    if (score >= 75) return 'A';
    if (score >= 65) return 'B';
    if (score >= 45) return 'C';
    if (score >= 30) return 'D';
    return 'F';
  }

  static int pointForGrade(String examLevel, String grade) {
    final lvl = examLevel.trim().toUpperCase();
    final g = grade.trim().toUpperCase();
    if (lvl == 'ACSEE') {
      return switch (g) {
        'A' => 1,
        'B' => 2,
        'C' => 3,
        'D' => 4,
        'E' => 5,
        'S' => 6,
        _ => 7,
      };
    }
    if (lvl == 'PSLE' || lvl == 'SFNA') {
      return switch (g) {
        'A' => 1,
        'B' => 2,
        'C' => 3,
        'D' => 4,
        _ => 5,
      };
    }
    // CSEE / FTNA
    return switch (g) {
      'A' => 1,
      'B' => 2,
      'C' => 3,
      'D' => 4,
      _ => 5,
    };
  }

  /// Evaluates official NECTA Points & Division from a candidate's subject grades.
  /// - CSEE / FTNA: Best 7 subjects (`7-17` I, `18-21` II, `22-25` III, `26-33` IV, `34-35` 0)
  /// - ACSEE: Best 3 principal subjects (`3-9` I, `10-12` II, `13-17` III, `18-19` IV, `20-21` 0)
  /// - PSLE / SFNA: Average grade A-E across subjects (no divisions; passes D or better)
  static NectaEvaluation evaluate({
    required String examLevel,
    required Map<String, String> grades,
  }) {
    final lvl = examLevel.trim().toUpperCase();
    final subjectPts = <String, int>{};
    for (final entry in grades.entries) {
      subjectPts[entry.key.trim().toUpperCase()] = pointForGrade(lvl, entry.value);
    }

    if (subjectPts.isEmpty) {
      return NectaEvaluation(examLevel: lvl, points: 0, division: '0', passed: false, subjectPoints: const {});
    }

    final sortedPts = subjectPts.values.toList()..sort();

    if (lvl == 'ACSEE') {
      final takeCount = sortedPts.length < 3 ? sortedPts.length : 3;
      final totalPts = sortedPts.take(takeCount).fold<int>(0, (s, p) => s + p);
      if (sortedPts.length < 3) {
        return NectaEvaluation(examLevel: lvl, points: totalPts, division: '0', passed: false, subjectPoints: subjectPts);
      }
      final div = totalPts <= 9
          ? 'I'
          : totalPts <= 12
              ? 'II'
              : totalPts <= 17
                  ? 'III'
                  : totalPts <= 19
                      ? 'IV'
                      : '0';
      return NectaEvaluation(
        examLevel: lvl,
        points: totalPts,
        division: div,
        passed: div != '0',
        subjectPoints: subjectPts,
      );
    }

    if (lvl == 'PSLE' || lvl == 'SFNA') {
      final sum = sortedPts.fold<int>(0, (s, p) => s + p);
      final avgPt = (sum / sortedPts.length).round();
      final grade = switch (avgPt) {
        1 => 'A',
        2 => 'B',
        3 => 'C',
        4 => 'D',
        _ => 'E',
      };
      return NectaEvaluation(
        examLevel: lvl,
        points: avgPt,
        division: grade,
        passed: avgPt <= 4,
        subjectPoints: subjectPts,
      );
    }

    // CSEE & FTNA (best 7 subjects)
    final takeCount = sortedPts.length < 7 ? sortedPts.length : 7;
    final totalPts = sortedPts.take(takeCount).fold<int>(0, (s, p) => s + p);
    if (sortedPts.length < 7) {
      return NectaEvaluation(examLevel: lvl, points: totalPts, division: '0', passed: false, subjectPoints: subjectPts);
    }
    final div = totalPts <= 17
        ? 'I'
        : totalPts <= 21
            ? 'II'
            : totalPts <= 25
                ? 'III'
                : totalPts <= 33
                    ? 'IV'
                    : '0';
    return NectaEvaluation(
      examLevel: lvl,
      points: totalPts,
      division: div,
      passed: div != '0',
      subjectPoints: subjectPts,
    );
  }

  /// Parses compact subject-grade input like `"CIV:B, HIST:A, GEO:B, KISW:A, ENGL:C, BIO:B, MATH:B"`.
  static Map<String, String> parseGradesInput(String raw) {
    final out = <String, String>{};
    for (final token in raw.split(RegExp(r'[,;\n]+'))) {
      final parts = token.split(RegExp(r'[:=]'));
      if (parts.length != 2) continue;
      final subj = parts[0].trim().toUpperCase();
      final grd = parts[1].trim().toUpperCase();
      if (subj.isNotEmpty && grd.isNotEmpty) {
        out[subj] = grd;
      }
    }
    return out;
  }

  /// Parses multi-row published NECTA HTML tables, CSV lines, or pasted result text into
  /// structured candidate result items ready for `importNectaResults`.
  /// Supports formats such as:
  /// - `<tr><td>S0101/0001</td><td>F</td><td>12</td><td>I</td><td>CIV - 'B' HIST - 'A' ...</td></tr>`
  /// - `S0101-0001, CIV:B, HIST:A, GEO:B, KISW:A, ENGL:C, BIO:B, MATH:A`
  static List<Map<String, dynamic>> parseBulkPublishedText({
    required String examLevel,
    required String rawText,
  }) {
    final lvl = examLevel.trim().toUpperCase();
    final rowsText = rawText
        .replaceAll(RegExp(r'</tr>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</t[dh]>', caseSensitive: false), ' | ')
        .replaceAll(RegExp(r'<[^>]+>'), ' ');

    final candPattern = RegExp(r'\b([SP]C?\d{4}[-/]\d{4})\b', caseSensitive: false);
    final gradePairPattern = RegExp(r"\b([A-Z]{2,8})\s*[-:=]\s*'?([A-FS])'?\b", caseSensitive: false);
    final divPattern = RegExp(r'\b(?:DIV(?:ISION)?\s*)?(I{1,3}|IV|0)\b', caseSensitive: false);

    final out = <Map<String, dynamic>>[];
    for (final rawLine in rowsText.split(RegExp(r'\r?\n'))) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final candMatch = candPattern.firstMatch(line);
      if (candMatch == null) continue;
      final candNo = candMatch.group(1)!.toUpperCase().replaceAll('/', '-');

      final afterCand = line.substring(candMatch.end);
      final grades = <String, String>{};
      for (final m in gradePairPattern.allMatches(afterCand)) {
        final subj = m.group(1)!.toUpperCase();
        if (subj == 'DIV' || subj == 'PTS' || subj == 'POINTS') continue;
        grades[subj] = m.group(2)!.toUpperCase();
      }

      String? division;
      if (grades.isEmpty) {
        final divMatch = divPattern.firstMatch(afterCand);
        division = divMatch?.group(1)?.toUpperCase();
      }

      out.add({
        'examLevel': lvl,
        'candidateNumber': candNo,
        if (grades.isNotEmpty) 'grades': grades,
        if (division != null) 'division': division,
      });
    }
    return out;
  }
}
