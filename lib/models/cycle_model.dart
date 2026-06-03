import 'dart:math';

/// 생리 주기 데이터 모델
///
/// 과학적 근거:
/// - 평균 주기 계산: Treloar et al. (1967), Am J Obstet Gynecol
/// - 가임기 6일 창: Wilcox et al. (1995), NEJM 333:1517-1521
/// - 황체기 고정 14일: Baird et al. (정상 범위 12~16일, 앱 수준 단순화)
/// - 불규칙 주기 기준: ACOG — 주기 변동 7일 이상
/// - 정상 주기 범위: WHO 기준 21~35일
/// - 정상 생리 기간: WHO 기준 3~7일

class CycleModel {
  final List<DateTime> periodDates;

  /// 황체기 고정값
  static const int lutealPhase = 14;

  /// 가임기: 배란 전 5일 + 배란일 + 배란 후 1일 (Wilcox 1995)
  static const int fertileDaysBefore = 5;
  static const int fertileDaysAfter = 1;

  /// 생리 기간 기본값 (사용자 미입력 시, WHO 기준 중간값)
  static const int defaultPeriodDuration = 4;

  /// 기본 주기 fallback — 데이터 부족 시에만 사용, 예측 표시는 하지 않음
  static const int defaultCycleLength = 28;

  /// 불규칙 주기 판단 기준: 표준편차 7일 이상 (ACOG)
  static const double irregularThreshold = 7.0;

  const CycleModel({required this.periodDates});

  // ─────────────────────────────────────────
  // 기본 getter
  // ─────────────────────────────────────────

  /// 최소 2회 기록이 있어야 예측 가능
  bool get hasEnoughData => periodDates.length >= 2;

  /// 정렬된 날짜 목록 (오름차순)
  List<DateTime> get _sortedAsc =>
      ([...periodDates]..sort((a, b) => a.compareTo(b)));

  /// 마지막 생리 시작일
  DateTime? get lastPeriodStart {
    if (periodDates.isEmpty) return null;
    return _sortedAsc.last;
  }

  DateTime get _lastPeriod => _sortedAsc.last;

  // ─────────────────────────────────────────
  // 주기 계산
  // ─────────────────────────────────────────

  /// 정상 범위(21~35일) 주기 목록 (최근 3개 — 최근 3개월 반영)
  /// 세션 간격만 계산 — 같은 생리 내 연속 날짜 간격 제외
  List<int> get _validCycles {
    final sessions = _getSessions();
    final cycles = <int>[];
    for (int i = sessions.length - 1; i >= 1 && cycles.length < 3; i--) {
      final diff = sessions[i].difference(sessions[i - 1]).inDays;
      if (diff >= 21 && diff <= 35) cycles.add(diff);
    }
    return cycles;
  }

  /// 범위 밖(21~35일 외) 주기가 존재하는지
  /// 세션(생리 시작일) 간격만 체크 — 같은 생리 내 연속 날짜는 제외
  bool get hasOutOfRangeData {
    final sessions = _getSessions();
    if (sessions.length < 2) return false;
    for (int i = 1; i < sessions.length; i++) {
      final diff = sessions[i].difference(sessions[i - 1]).inDays;
      if (diff < 21 || diff > 35) return true;
    }
    return false;
  }

  /// 평균 주기 (유효 데이터가 없으면 null 반환 — fallback 28일 사용 안 함)
  int? get averageCycleLengthOrNull {
    final cycles = _validCycles;
    if (cycles.isEmpty) return null;
    return (cycles.reduce((a, b) => a + b) / cycles.length).round();
  }

  /// 평균 주기 (표시용 — 없으면 28 fallback)
  int get averageCycleLength => averageCycleLengthOrNull ?? defaultCycleLength;

  /// 주기 불규칙 여부 (표준편차 7일 이상, ACOG 기준)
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
  // 예측 날짜
  // ─────────────────────────────────────────

  /// 다음 예상 생리 시작일
  /// - 데이터 1회: 마지막 생리 시작일 + 28일 (기본값)
  /// - 데이터 2회 이상: 현재 생리 시작일 + 실제 평균 주기
  DateTime? get nextPeriodDate {
    if (periodDates.isEmpty) return null;

    final sessions = _getSessions();

    // 데이터 1회 — 28일 기본값으로 예측
    if (sessions.length == 1) {
      return sessions.first.add(const Duration(days: defaultCycleLength));
    }

    // 데이터 2회 이상 — 실제 평균 주기 사용
    final avg = averageCycleLengthOrNull ?? defaultCycleLength;
    final currentPeriodStart = sessions.last;
    return currentPeriodStart.add(Duration(days: avg));
  }

  /// 예상 배란일
  DateTime? get ovulationDate {
    if (nextPeriodDate == null) return null;
    return nextPeriodDate!.subtract(const Duration(days: lutealPhase));
  }

  /// 예상 가임기 시작 (불규칙이면 null)
  DateTime? get fertileStart {
    if (ovulationDate == null || isIrregular) return null;
    return ovulationDate!.subtract(const Duration(days: fertileDaysBefore));
  }

  /// 예상 가임기 종료 (불규칙이면 null)
  DateTime? get fertileEnd {
    if (ovulationDate == null || isIrregular) return null;
    return ovulationDate!.add(const Duration(days: fertileDaysAfter));
  }

  // ─────────────────────────────────────────
  // 상태 판단
  // ─────────────────────────────────────────

  /// 생리 예정일이 지났는데 아직 생리가 없는지 (지연 감지)
  /// 예정일 +7일까지 기다린 후 알림 (단순 지연 허용 범위)
  bool get isPeriodLate {
    if (nextPeriodDate == null) return false;
    final today = _toDate(DateTime.now());
    final expectedDate = _toDate(nextPeriodDate!);
    // 예정일 +7일 초과 && 해당 날짜에 생리 기록 없음
    if (today.difference(expectedDate).inDays > 7) {
      final hasNewPeriod = periodDates.any((pd) =>
          !_toDate(pd).isBefore(expectedDate));
      return !hasNewPeriod;
    }
    return false;
  }

  /// 현재 생리 세션이 7일을 초과하는지 (과다월경 감지)
  bool get isHeavyBleeding {
    final sessions = _getSessions();
    if (sessions.isEmpty) return false;
    final currentStart = sessions.last;
    final currentDates = periodDates
        .map(_toDate)
        .where((pd) => !pd.isBefore(currentStart) &&
            pd.difference(currentStart).inDays < 30)
        .toList();
    return currentDates.length > 7;
  }

  /// 오늘이 현재 생리 기간 안인지
  bool get isCurrentlyOnPeriod {
    if (periodDates.isEmpty) return false;
    final today = _toDate(DateTime.now());
    final start = _toDate(_lastPeriod);
    final end = start.add(const Duration(days: defaultPeriodDuration));
    return !today.isBefore(start) && !today.isAfter(end);
  }

  /// 특정 날짜의 상태 반환
  DayStatus getDayStatus(DateTime date) {
    final d = _toDate(date);

    // ── 1순위: 실제 기록된 생리일 (사용자가 직접 체크한 날만) ──────
    for (final pd in periodDates) {
      if (_toDate(pd) == d) {
        return DayStatus.period;
      }
    }

    // ── 예측 불가 조건 ──────────────────────────────
    // 데이터 부족 or 유효 주기 없음 → 아무것도 표시 안 함
    if (nextPeriodDate == null) return DayStatus.none;

    // ── 현재 생리 세션 차단 ────────────────────────
    // 현재 생리로 기록된 날짜는 이미 1순위에서 period로 처리됨
    // 현재 세션 시작일 ~ 마지막 기록일 사이 미체크 날짜만 none 처리
    final sessions = _getSessions();
    if (sessions.isNotEmpty) {
      final currentSessionStart = sessions.last;
      final currentSessionDates = periodDates
          .map(_toDate)
          .where((pd) => !pd.isBefore(currentSessionStart) &&
              pd.difference(currentSessionStart).inDays < 7)
          .toList()
        ..sort((a, b) => a.compareTo(b));
      final currentSessionEnd = currentSessionDates.isNotEmpty
          ? currentSessionDates.last
          : currentSessionStart;
      // 현재 세션 사이 날짜(미체크)만 none — 이후 날짜는 예측 표시 허용
      if (d.isAfter(currentSessionStart) && d.isBefore(currentSessionEnd)) {
        return DayStatus.none;
      }
    }

    // ── 2순위: 가임기 (불규칙이면 표시 안 함) ───────
    if (fertileStart != null && fertileEnd != null) {
      final fs = _toDate(fertileStart!);
      final fe = _toDate(fertileEnd!);
      if (!d.isBefore(fs) && !d.isAfter(fe)) {
        return DayStatus.fertile;
      }
    }

    // ── 3순위: 예상 생리일 (다음 1회만) ────────────
    final np = _toDate(nextPeriodDate!);
    final npEnd = np.add(const Duration(days: defaultPeriodDuration));
    if (!d.isBefore(np) && !d.isAfter(npEnd)) {
      return DayStatus.expectedPeriod;
    }

    // ── 4순위: 안전기 (불규칙이면 표시 안 함) ───────
    if (!isIrregular && !d.isBefore(_toDate(_lastPeriod))) {
      return DayStatus.safe;
    }

    return DayStatus.none;
  }

  // ─────────────────────────────────────────
  // 토글 / 유틸
  // ─────────────────────────────────────────

  CycleModel togglePeriodDate(DateTime date) {
    final d = _toDate(date);
    final exists =
        periodDates.any((pd) => _toDate(pd) == d);
    if (exists) {
      return CycleModel(
        periodDates:
            periodDates.where((pd) => _toDate(pd) != d).toList(),
      );
    } else {
      return CycleModel(periodDates: [...periodDates, d]);
    }
  }

  bool isPeriodDate(DateTime date) {
    return periodDates.any((pd) => _toDate(pd) == _toDate(date));
  }

  /// 생리 날짜들을 세션(21일 이상 간격)으로 분리한 시작일 목록 반환
  /// 생리 기간은 최대 7일이므로 21일 이상 차이나야 다른 생리 주기
  /// → 생리를 오래 기록해도 같은 세션으로 처리되어 다음 생리 예정일 오류 방지
  List<DateTime> _getSessions() {
    final sorted = _sortedAsc;
    final sessions = <DateTime>[];
    for (final d in sorted) {
      final date = _toDate(d);
      if (sessions.isEmpty || date.difference(sessions.last).inDays >= 21) {
        sessions.add(date);
      }
    }
    return sessions;
  }

  DateTime _toDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
}

enum DayStatus {
  none,
  period,          // 실제 생리 중
  expectedPeriod,  // 예상 생리일 (다음 1회만)
  fertile,         // 가임기
  safe,            // 안전기
}