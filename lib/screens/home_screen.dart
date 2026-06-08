/// ============================================================
/// AI 코드 활용 명시 (바이브코딩)
/// - 작성 도구: Claude Sonnet (Anthropic) — claude.ai
/// - 활용 방식: 전체 코드 설계 및 작성, 에러 디버깅, 알고리즘 검증
/// - 주요 프롬프트: 역할 부여(여성의학과 의사), 과학적 근거 기반
///   예측 조건 명시, 반복 피드백을 통한 점진적 개선
/// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/cycle_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/status_card.dart';
import '../widgets/legend_chip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  CycleModel _model = const CycleModel(periodDates: []);
  final _storage = StorageService();
  DateTime _focusedDay = DateTime.now();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _loadData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final model = await _storage.loadCycle();
    setState(() => _model = model);
    _fadeController.forward();
  }

  Future<void> _onDayTapped(DateTime day, DateTime focused) async {
    HapticFeedback.lightImpact();
    final newModel = _model.togglePeriodDate(day);
    setState(() {
      _model = newModel;
      _focusedDay = focused;
    });
    await _storage.saveCycle(newModel);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  StatusCard(model: _model),
                  const SizedBox(height: 24),
                  _buildCalendarSection(),
                  const SizedBox(height: 16),
                  _buildLegend(),
                  const SizedBox(height: 16),
                  _buildDisclaimer(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: AppTheme.background,
      elevation: 0,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('🌙', style: TextStyle(fontSize: 14)),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Luna',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      actions: [
        if (_model.periodDates.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_model.periodDates.length}회 기록',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCalendarSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        locale: 'ko_KR',
        startingDayOfWeek: StartingDayOfWeek.sunday,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
          ),
          leftChevronIcon: const Icon(
            Icons.chevron_left_rounded,
            color: AppTheme.textMid,
            size: 22,
          ),
          rightChevronIcon: const Icon(
            Icons.chevron_right_rounded,
            color: AppTheme.textMid,
            size: 22,
          ),
          headerPadding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppTheme.divider, width: 1),
            ),
          ),
        ),
        daysOfWeekStyle: const DaysOfWeekStyle(
          weekdayStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.textLight,
          ),
          weekendStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryLight,
          ),
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          cellMargin: const EdgeInsets.all(4),
          defaultTextStyle: const TextStyle(
            fontSize: 14,
            color: AppTheme.textDark,
            fontWeight: FontWeight.w500,
          ),
          weekendTextStyle: const TextStyle(
            fontSize: 14,
            color: AppTheme.primary,
            fontWeight: FontWeight.w500,
          ),
          todayDecoration: BoxDecoration(
            border: Border.all(color: AppTheme.primary, width: 1.5),
            shape: BoxShape.circle,
          ),
          todayTextStyle: const TextStyle(
            fontSize: 14,
            color: AppTheme.primary,
            fontWeight: FontWeight.w700,
          ),
          selectedDecoration: const BoxDecoration(
            color: AppTheme.primary,
            shape: BoxShape.circle,
          ),
        ),
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) =>
              _buildDayCell(day, focusedDay),
          todayBuilder: (context, day, focusedDay) =>
              _buildDayCell(day, focusedDay, isToday: true),
          outsideBuilder: (context, day, focusedDay) =>
              const SizedBox.shrink(),
        ),
        onDaySelected: _onDayTapped,
        onPageChanged: (focusedDay) =>
            setState(() => _focusedDay = focusedDay),
      ),
    );
  }

  Widget _buildDayCell(
    DateTime day,
    DateTime focusedDay, {
    bool isToday = false,
  }) {
    final status = _model.getDayStatus(day);
    final isPeriod = _model.isPeriodDate(day);

    Color? bgColor;
    Color textColor = AppTheme.textDark;
    bool isCircle = isPeriod;

    switch (status) {
      case DayStatus.period:
        bgColor = isPeriod ? AppTheme.primary : AppTheme.periodLight;
        textColor = isPeriod ? Colors.white : AppTheme.primary;
        isCircle = true;
        break;
      case DayStatus.fertile:
        bgColor = AppTheme.fertileLight;
        textColor = AppTheme.fertile;
        break;
      case DayStatus.expectedPeriod:
        bgColor = AppTheme.primarySoft;
        textColor = AppTheme.primary;
        break;
      case DayStatus.safe:
        bgColor = AppTheme.safeLight;
        textColor = AppTheme.safe;
        break;
      case DayStatus.none:
        bgColor = null;
        textColor =
            day.weekday == DateTime.saturday || day.weekday == DateTime.sunday
                ? AppTheme.primaryLight
                : AppTheme.textDark;
        break;
    }

    return GestureDetector(
      onTap: () => _onDayTapped(day, focusedDay),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: bgColor,
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : BorderRadius.circular(10),
          border: isToday
              ? Border.all(color: AppTheme.primary, width: 1.5)
              : null,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight:
                      isPeriod || isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isPeriod ? Colors.white : textColor,
                ),
              ),
              if (isPeriod)
                Container(
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(top: 1),
                  decoration: const BoxDecoration(
                    color: Colors.white70,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          LegendChip(color: AppTheme.primary, label: '생리'),
          LegendChip(color: AppTheme.fertile, label: '가임기'),
          LegendChip(color: AppTheme.primaryLight, label: '생리 예정'),
          LegendChip(color: AppTheme.safe, label: '안전기'),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.divider.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('⚠️', style: TextStyle(fontSize: 13)),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '이 앱의 예측은 통계적 추정값이에요. 피임 수단으로 절대 사용하지 마세요. 임신·피임 계획은 반드시 산부인과 전문의와 상담하세요.',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.textLight,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}