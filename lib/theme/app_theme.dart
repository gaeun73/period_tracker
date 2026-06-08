/// ============================================================
/// AI 코드 활용 명시 (바이브코딩)
/// - 작성 도구: Claude Sonnet (Anthropic) — claude.ai
/// - 활용 방식: 전체 코드 설계 및 작성, 에러 디버깅, 알고리즘 검증
/// - 주요 프롬프트: 역할 부여(여성의학과 의사), 과학적 근거 기반
///   예측 조건 명시, 반복 피드백을 통한 점진적 개선
/// ============================================================
import 'package:flutter/material.dart';

class AppTheme {
  // Color palette — warm blush & dusty rose with cream
  static const Color primary = Color(0xFFE8748A);       // dusty rose
  static const Color primaryLight = Color(0xFFF4A7B5);  // blush
  static const Color primarySoft = Color(0xFFFDE8EC);   // petal
  static const Color fertile = Color(0xFF7CC4A0);       // sage green
  static const Color fertileLight = Color(0xFFD4EDE3);  // mint mist
  static const Color safe = Color(0xFFB8C8E8);          // powder blue
  static const Color safeLight = Color(0xFFE8EEF8);     // sky mist
  static const Color period = Color(0xFFE8748A);        // rose
  static const Color periodLight = Color(0xFFFDE8EC);   // petal
  static const Color background = Color(0xFFFDF8F9);    // warm white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF2D1F2B);      // dark plum
  static const Color textMid = Color(0xFF7A5F70);       // mauve
  static const Color textLight = Color(0xFFB89AAA);     // pale mauve
  static const Color divider = Color(0xFFF0E4E8);

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: primary,
      secondary: fertile,
      surface: surface,
    ),
    scaffoldBackgroundColor: background,
    fontFamily: 'Pretendard',
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textDark,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textDark,
        letterSpacing: -0.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textDark,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        color: textMid,
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        color: textMid,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: textLight,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Pretendard',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textDark,
        letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: textDark),
    ),
  );
}