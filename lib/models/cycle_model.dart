/// ============================================================
/// AI 코드 활용 명시 (바이브코딩)
/// - 작성 도구: Claude Sonnet (Anthropic) — claude.ai
/// - 활용 방식: 전체 코드 설계 및 작성, 에러 디버깅, 알고리즘 검증
/// - 주요 프롬프트: 역할 부여(여성의학과 의사), 과학적 근거 기반
///   예측 조건 명시, 반복 피드백을 통한 점진적 개선
/// ============================================================
import 'dart:math';

/// 생리 주기 데이터 모델
///
/// 과학적 근거:
/// - 평균 주기 계산: Treloar et al. (1967), Am J Obstet Gynecol
/// - 가임기 6일 창: Wilcox et al. (1995), NEJM 333:1517-1521
/// - 황체기 고정 14일: Baird et al.
/// - 불규칙 주기 기준: ACOG — 주기 변동 7일 이상
/// - 정상 주기 범위: WHO 기준 21~35일

class CycleModel {
  final List<DateTime> periodDates;

  static const int lutealPhase = 14;
  static const int fertileDaysBefore = 5;
  static const int fertileDaysAfter = 1;
  static const int defaultPeriodDuration = 4;
  static const int defaultCycleLength = 28;
  static const double irregularThreshold = 7.0;

  /// 미래 예측 횟수 (약 6개월)
  static const int futurePredictionCount = 6;

  const CycleModel({required this.periodDates});

  // ─────────────────────────────────────────
  // 세션 분리
  // ─────────────────────────────────────────

  /// 세션 시작일 기준 14일 이상 차이나면 새 세션
  List<DateTime> _getSessions() {
    final sorted = ([...periodDates]..sort((a, b) => a.compareTo(b)));
    final sessions = <DateTime>[];
    for (final d in sorted) {
      final date = _toDate(d);
      if (sessions.isEmpty || date.difference(sessions.last).inDays >= 14) {
        sessions.add(date);
      }
    }
    return sessions;
  }

  /// 세션의 마지막 기록일
  DateTime _getSessionEnd(DateTime sessionStart) {
    final dates = periodDates
        .map(_toDate)
        .where((pd) =>
            !pd.isBefore(sessionStart) &&
            pd.difference(sessionStart).inDays < 14)
        .toList()
      ..sort((a, b) => a.compareTo(b));
    return dates.isNotEmpty ? dates.last : sessionStart;
  }

  // ─────────────────────────────────────────
  // 주기 계산
  // ─────────────────────────────────────────

  /// 세션 i 기준 최근 3개 평균 주기
  int _avgForSession(List<DateTime> sessions, int i) {
    final cycles = <int>[];
    for (int j = i; j >= 1 && cycles.length < 3; j--) {
      final diff = sessions[j].difference(sessions[j - 1]).inDays;
      if (diff >= 21 && diff <= 35) cycles.add(diff);
    }
    if (cycles.isEmpty) return defaultCycleLength;
    return (cycles.reduce((a, b) => a + b) / cycles.length).round();
  }

  List<int> get _validCycles {
    final sessions = _getSessions();
    final cycles = <int>[];
    for (int i = sessions.length - 1; i >= 1 && cycles.length < 3; i--) {
      final diff = sessions[i].difference(sessions[i - 1]).inDays;
      if (diff >= 21 && diff <= 35) cycles.add(diff);
    }
    return cycles;
  }

  bool get hasEnoughData => _getSessions().length >= 2;

  bool get hasOutOfRangeData {
    final sessions = _getSessions();
    if (sessions.length < 2) return false;
    for (int i = 1; i < sessions.length; i++) {
      final diff = sessions[i].difference(sessions[i - 1]).inDays;
      if (diff < 21 || diff > 35) return true;
    }
    return false;
  }

  int? get averageCycleLengthOrNull {
    final cycles = _validCycles;
    if (cycles.isEmpty) return null;
    return (cycles.reduce((a, b) => a + b) / cycles.length).round();
  }

  int get averageCycleLength => averageCycleLengthOrNull ?? defaultCycleLength;

  bool get isIrregular {
    final cycles = _validCycles;
    if (cycles.length < 2) return false;
    final avg = cycles.reduce((a, b) => a + b) / cycles.length;
    final variance =
        cycles.map((c) => pow(c - avg, 2)).reduce((a, b) => a + b) /
            cycles.length;
    return sqrt(variance) >= irregularThreshold;
  }

  // ─────────────────────────────────────────
  // 예측 날짜 (status_card용)
  // ─────────────────────────────────────────

  DateTime? get lastPeriodStart {
    final sessions = _getSessions();
    if (sessions.isEmpty) return null;
    return sessions.last;
  }

  DateTime? get nextPeriodDate {
    if (periodDates.isEmpty) return null;
    final sessions = _getSessions();
    final avg = _avgForSession(sessions, sessions.length - 1);
    return sessions.last.add(Duration(days: avg));
  }

  DateTime? get ovulationDate {
    if (nextPeriodDate == null) return null;
    return nextPeriodDate!.subtract(const Duration(days: lutealPhase));
  }

  DateTime? get fertileStart {
    if (ovulationDate == null || isIrregular) return null;
    return ovulationDate!.subtract(const Duration(days: fertileDaysBefore));
  }

  DateTime? get fertileEnd {
    if (ovulationDate == null || isIrregular) return null;
    return ovulationDate!.add(const Duration(days: fertileDaysAfter));
  }

  // ─────────────────────────────────────────
  // 상태 판단
  // ─────────────────────────────────────────

  bool get isCurrentlyOnPeriod {
    if (periodDates.isEmpty) return false;
    final sessions = _getSessions();
    if (sessions.isEmpty) return false;
    final today = _toDate(DateTime.now());
    final sessionStart = sessions.last;
    final sessionEnd = _getSessionEnd(sessionStart);
    return !today.isBefore(sessionStart) && !today.isAfter(sessionEnd);
  }

  bool get isPeriodLate {
    if (nextPeriodDate == null) return false;
    final today = _toDate(DateTime.now());
    final expected = _toDate(nextPeriodDate!);
    if (today.difference(expected).inDays > 7) {
      return !periodDates.any((pd) => !_toDate(pd).isBefore(expected));
    }
    return false;
  }

  bool get isHeavyBleeding {
    final sessions = _getSessions();
    if (sessions.isEmpty) return false;
    final sessionEnd = _getSessionEnd(sessions.last);
    return sessionEnd.difference(sessions.last).inDays >= 7;
  }

  /// 특정 날짜의 상태 반환
  DayStatus getDayStatus(DateTime date) {
    final d = _toDate(date);
    final sessions = _getSessions();

    // ── 1순위: 실제 기록된 생리일 ──────────────────
    for (final pd in periodDates) {
      if (_toDate(pd) == d) return DayStatus.period;
    }

    if (sessions.isEmpty) return DayStatus.none;

    // ── 과거 세션별 가임기·안전기 계산 ────────────
    for (int i = 0; i < sessions.length; i++) {
      final sessionStart = sessions[i];
      final sessionEnd = _getSessionEnd(sessionStart);
      final avg = _avgForSession(sessions, i);
      final nextExpected = sessionStart.add(Duration(days: avg));

      // 세션 내 미체크 공백 차단
      if (d.isAfter(sessionStart) && d.isBefore(sessionEnd)) {
        return DayStatus.none;
      }

      if (!isIrregular) {
        final ovul = nextExpected.subtract(const Duration(days: lutealPhase));
        final fStart = ovul.subtract(const Duration(days: fertileDaysBefore));
        final fEnd = ovul.add(const Duration(days: fertileDaysAfter));

        // 가임기
        if (!d.isBefore(fStart) && !d.isAfter(fEnd)) {
          return DayStatus.fertile;
        }
        // 전기 안전기
        if (d.isAfter(sessionEnd) && d.isBefore(fStart)) {
          return DayStatus.safe;
        }
        // 후기 안전기: 가임기 종료 ~ 다음 세션 시작 전날
        // (다음 세션이 있으면 그 전날까지, 없으면 nextExpected 전날까지)
        final safeUntil = (i + 1 < sessions.length)
            ? sessions[i + 1].subtract(const Duration(days: 1))
            : nextExpected.subtract(const Duration(days: 1));
        if (d.isAfter(fEnd) && !d.isAfter(safeUntil)) {
          return DayStatus.safe;
        }
      }
    }

    // ── 미래 6회 예측 (마지막 세션 기준) ───────────
    if (sessions.isNotEmpty) {
      final lastSession = sessions.last;
      final avg = _avgForSession(sessions, sessions.length - 1);

      for (int f = 1; f <= futurePredictionCount; f++) {
        final futureStart = lastSession.add(Duration(days: avg * f));
        final futureEnd = futureStart.add(const Duration(days: defaultPeriodDuration));

        // 예상 생리일
        if (!d.isBefore(futureStart) && !d.isAfter(futureEnd)) {
          return DayStatus.expectedPeriod;
        }

        if (!isIrregular) {
          final futureOvul = futureStart.subtract(const Duration(days: lutealPhase));
          final ffStart = futureOvul.subtract(const Duration(days: fertileDaysBefore));
          final ffEnd = futureOvul.add(const Duration(days: fertileDaysAfter));

          // 미래 가임기
          if (!d.isBefore(ffStart) && !d.isAfter(ffEnd)) {
            return DayStatus.fertile;
          }

          // 미래 전기 안전기: 이전 예상 생리 종료 다음날 ~ 가임기 시작 전날
          final prevEnd = f == 1
              ? _getSessionEnd(lastSession)
              : lastSession
                  .add(Duration(days: avg * (f - 1)))
                  .add(const Duration(days: defaultPeriodDuration));
          if (!d.isBefore(prevEnd) && d.isBefore(ffStart)) {
            return DayStatus.safe;
          }

          // 미래 후기 안전기: 가임기 종료 다음날 ~ 다음 예상 생리 전날
          if (d.isAfter(ffEnd) && d.isBefore(futureStart)) {
            return DayStatus.safe;
          }
        }
      }
    }

    return DayStatus.none;
  }

  // ─────────────────────────────────────────
  // 토글 / 유틸
  // ─────────────────────────────────────────

  CycleModel togglePeriodDate(DateTime date) {
    final d = _toDate(date);
    final exists = periodDates.any((pd) => _toDate(pd) == d);
    if (exists) {
      return CycleModel(
        periodDates: periodDates.where((pd) => _toDate(pd) != d).toList(),
      );
    } else {
      return CycleModel(periodDates: [...periodDates, d]);
    }
  }

  bool isPeriodDate(DateTime date) {
    return periodDates.any((pd) => _toDate(pd) == _toDate(date));
  }

  DateTime _toDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
}

enum DayStatus {
  none,
  period,
  expectedPeriod,
  fertile,
  safe,
}