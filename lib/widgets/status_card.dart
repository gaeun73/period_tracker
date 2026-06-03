import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cycle_model.dart';
import '../theme/app_theme.dart';

class StatusCard extends StatelessWidget {
  final CycleModel model;

  const StatusCard({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('M월 d일');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 다음 생리 예정일 ──────────────────────
          _infoRow(
            emoji: '🩸',
            label: '다음 생리 예정일',
            value: model.nextPeriodDate != null && !model.isCurrentlyOnPeriod
                ? fmt.format(model.nextPeriodDate!)
                : '기록 필요',
            color: AppTheme.primary,
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.divider, height: 1),
          const SizedBox(height: 16),

          // ── 예상 가임기 ───────────────────────────
          _infoRow(
            emoji: '🌿',
            label: '예상 가임기',
            value: model.isIrregular
                ? '불규칙 주기 (예측 불가)'
                : (model.fertileStart != null && model.fertileEnd != null
                    ? '${fmt.format(model.fertileStart!)} ~ ${fmt.format(model.fertileEnd!)}'
                    : (model.periodDates.isEmpty ? '기록 필요' : '데이터 부족')),
            color: AppTheme.fertile,
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.divider, height: 1),
          const SizedBox(height: 16),

          // ── 예상 안전기 ───────────────────────────
          _safeRow(fmt),

          // ── 평균 주기 ─────────────────────────────
          if (model.hasEnoughData && model.averageCycleLengthOrNull != null) ...[
            const SizedBox(height: 16),
            const Divider(color: AppTheme.divider, height: 1),
            const SizedBox(height: 16),
            _infoRow(
              emoji: '🔄',
              label: '평균 주기',
              value: '${model.averageCycleLength}일',
              color: AppTheme.textMid,
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow({
    required String emoji,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textLight,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _safeRow(DateFormat fmt) {
    String value;
    if (model.isIrregular) {
      value = '불규칙 주기 (예측 불가)';
    } else if (model.nextPeriodDate != null && model.fertileStart != null) {
      // 안전기 = 현재 생리 종료 후 ~ 가임기 시작 전 + 예상 생리일 이후
      final safeEnd = model.fertileStart!.subtract(const Duration(days: 1));
      final sessions = model.lastPeriodStart;
      if (sessions != null) {
        value = '가임기 전: ~ ${fmt.format(safeEnd)}';
      } else {
        value = '기록 필요';
      }
    } else {
      value = '기록 필요';
    }

    return _infoRow(
      emoji: '☁️',
      label: '예상 안전기',
      value: value,
      color: AppTheme.safe,
    );
  }
}