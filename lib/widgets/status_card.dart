/// ============================================================
/// AI 코드 활용 명시 (바이브코딩)
/// - 작성 도구: Claude Sonnet (Anthropic) — claude.ai
/// - 활용 방식: 전체 코드 설계 및 작성, 에러 디버깅, 알고리즘 검증
/// - 주요 프롬프트: 역할 부여(여성의학과 의사), 과학적 근거 기반
///   예측 조건 명시, 반복 피드백을 통한 점진적 개선
/// ============================================================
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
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
                  fontSize: 14,
                  color: color,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _safeRow(DateFormat fmt) {
    if (model.isIrregular) {
      return _infoRow(
        emoji: '☁️',
        label: '예상 안전기',
        value: '불규칙 주기 (예측 불가)',
        color: AppTheme.safe,
      );
    }

    if (model.fertileStart == null ||
        model.fertileEnd == null ||
        model.nextPeriodDate == null ||
        model.lastPeriodStart == null) {
      return _infoRow(
        emoji: '☁️',
        label: '예상 안전기',
        value: '기록 필요',
        color: AppTheme.safe,
      );
    }

    // 전기 안전기: 현재 생리 세션 시작일 다음 날 ~ 가임기 시작 전날
    final earlyStart = model.lastPeriodStart!.add(const Duration(days: 1));
    final earlyEnd = model.fertileStart!.subtract(const Duration(days: 1));

    // 후기 안전기: 가임기 끝난 다음 날 ~ 다음 생리 예정일 전날
    final lateStart = model.fertileEnd!.add(const Duration(days: 1));
    final lateEnd = model.nextPeriodDate!.subtract(const Duration(days: 1));

    final hasEarly = earlyStart.isBefore(earlyEnd) || earlyStart == earlyEnd;
    final hasLate = lateStart.isBefore(lateEnd) || lateStart == lateEnd;

    String value;
    if (hasEarly && hasLate) {
      value = '전기  ${fmt.format(earlyStart)} ~ ${fmt.format(earlyEnd)}\n후기  ${fmt.format(lateStart)} ~ ${fmt.format(lateEnd)}';
    } else if (hasEarly) {
      value = '전기  ${fmt.format(earlyStart)} ~ ${fmt.format(earlyEnd)}';
    } else if (hasLate) {
      value = '후기  ${fmt.format(lateStart)} ~ ${fmt.format(lateEnd)}';
    } else {
      value = '안전기 없음 (주기가 짧아요)';
    }

    return _infoRow(
      emoji: '☁️',
      label: '예상 안전기',
      value: value,
      color: AppTheme.safe,
    );
  }
}