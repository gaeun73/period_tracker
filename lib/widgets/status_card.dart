import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cycle_model.dart';
import '../theme/app_theme.dart';

class StatusCard extends StatelessWidget {
  final CycleModel model;

  const StatusCard({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final status = model.getDayStatus(today);

    return Column(
      children: [
        // ── 메인 카드 ──────────────────────────────
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _gradientColors(status),
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _shadowColor(status),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(_statusEmoji(status),
                      style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _statusTitle(status),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _statusSubtitle(status),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (model.periodDates.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 14),
                _infoRow(),
              ],
            ],
          ),
        ),

        // ── 경고 배너들 ────────────────────────────
        if (model.isIrregular) ...[
          const SizedBox(height: 10),
          _warningBanner(
            icon: '⚡',
            color: const Color(0xFFF59E0B),
            text: '주기가 불규칙해요. 가임기·안전기 예측을 표시하지 않아요.',
          ),
        ],
        if (model.hasOutOfRangeData) ...[
          const SizedBox(height: 10),
          _warningBanner(
            icon: '🏥',
            color: const Color(0xFFEF4444),
            text: '21~35일 범위를 벗어난 주기가 있어요. 산부인과 상담을 권장해요.',
          ),
        ],
        if (!model.hasEnoughData && model.periodDates.isNotEmpty) ...[
          const SizedBox(height: 10),
          _warningBanner(
            icon: '📝',
            color: const Color(0xFF6B7280),
            text: '생리일을 2회 이상 기록하면 예측이 시작돼요.',
          ),
        ],
      ],
    );
  }

  Widget _infoRow() {
    final fmt = DateFormat('M월 d일');
    final showNext =
        model.nextPeriodDate != null && !model.isCurrentlyOnPeriod;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        if (showNext)
          _infoItem('다음 생리', fmt.format(model.nextPeriodDate!), '🩸'),
        if (model.fertileStart != null)
          _infoItem('가임기 시작', fmt.format(model.fertileStart!), '🌿'),
        if (model.hasEnoughData && model.averageCycleLengthOrNull != null)
          _infoItem('평균 주기', '${model.averageCycleLength}일', '🔄')
        else
          _infoItem('주기', '기록 필요', '🔄'),
      ],
    );
  }

  Widget _infoItem(String label, String value, String emoji) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _warningBanner({
    required String icon,
    required Color color,
    required String text,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _gradientColors(DayStatus status) {
    switch (status) {
      case DayStatus.period:
        return [const Color(0xFFE8748A), const Color(0xFFD4526A)];
      case DayStatus.fertile:
        return [const Color(0xFF5BAE8A), const Color(0xFF3D9470)];
      case DayStatus.expectedPeriod:
        return [const Color(0xFFF4A7B5), const Color(0xFFE8748A)];
      case DayStatus.safe:
        return [const Color(0xFF7A9CC8), const Color(0xFF5B80B8)];
      case DayStatus.none:
        return [const Color(0xFF9B7EA8), const Color(0xFF7B5E8A)];
    }
  }

  Color _shadowColor(DayStatus status) {
    switch (status) {
      case DayStatus.period:
        return AppTheme.primary.withValues(alpha: 0.35);
      case DayStatus.fertile:
        return AppTheme.fertile.withValues(alpha: 0.35);
      case DayStatus.expectedPeriod:
        return AppTheme.primaryLight.withValues(alpha: 0.35);
      case DayStatus.safe:
        return AppTheme.safe.withValues(alpha: 0.35);
      case DayStatus.none:
        return Colors.purple.withValues(alpha: 0.2);
    }
  }

  String _statusEmoji(DayStatus status) {
    switch (status) {
      case DayStatus.period:        return '🌹';
      case DayStatus.fertile:       return '🌿';
      case DayStatus.expectedPeriod:return '🔮';
      case DayStatus.safe:          return '☁️';
      case DayStatus.none:          return '🌙';
    }
  }

  String _statusTitle(DayStatus status) {
    switch (status) {
      case DayStatus.period:        return '생리 중';
      case DayStatus.fertile:       return '가임기';
      case DayStatus.expectedPeriod:return '생리 예정일';
      case DayStatus.safe:          return '안전기';
      case DayStatus.none:          return '기록을 시작해요';
    }
  }

  String _statusSubtitle(DayStatus status) {
    switch (status) {
      case DayStatus.period:        return '몸을 따뜻하게 하고 충분히 쉬어요';
      case DayStatus.fertile:       return '임신 가능성이 높은 시기예요';
      case DayStatus.expectedPeriod:return '생리가 곧 시작될 수 있어요';
      case DayStatus.safe:          return '생리 가능성이 낮은 시기예요';
      case DayStatus.none:          return '생리 날짜를 탭해서 기록해주세요';
    }
  }
}
