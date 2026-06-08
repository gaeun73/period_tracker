/// ============================================================
/// AI 코드 활용 명시 (바이브코딩)
/// - 작성 도구: Claude Sonnet (Anthropic) — claude.ai
/// - 활용 방식: 전체 코드 설계 및 작성, 에러 디버깅, 알고리즘 검증
/// - 주요 프롬프트: 역할 부여(여성의학과 의사), 과학적 근거 기반
///   예측 조건 명시, 반복 피드백을 통한 점진적 개선
/// ============================================================
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cycle_model.dart';

class StorageService {
  static const String _key = 'period_dates';

  Future<CycleModel> loadCycle() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final dates = raw
        .map((s) => DateTime.tryParse(s))
        .whereType<DateTime>()
        .toList();
    return CycleModel(periodDates: dates);
  }

  Future<void> saveCycle(CycleModel model) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = model.periodDates
        .map((d) => d.toIso8601String())
        .toList();
    await prefs.setStringList(_key, raw);
  }
}