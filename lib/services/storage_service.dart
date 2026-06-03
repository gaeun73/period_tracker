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
