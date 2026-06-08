# 🌙 Luna — 생리 주기 예측 앱

> Flutter 기반 WHO·ACOG 가이드라인 적용 생리 주기 예측 앱

---

## 📱 소개

기존 생리 앱은 광고, 쇼핑몰 연동, 커뮤니티, 과도한 증상 기록 요구 등으로 인해 정작 필요한 정보를 찾기 어렵습니다.  
Luna는 **생리 시작일 탭 한 번**으로 다음 생리 예정일·가임기·안전기를 자동 예측하는 미니멀 앱입니다.

---

## ✨ 주요 기능

- 🩸 **생리 기록** — 날짜 탭 한 번으로 기록 완료
- 🔮 **다음 생리 예정일 예측** — 최근 3개월 평균 주기 기반
- 🌿 **가임기 예측** — 황체기 역산법 (Wilcox 1995, NEJM)
- ☁️ **안전기 예측** — 전기·후기 2구간 표시
- 📅 **미래 6개월 예측** — 캘린더에 선제적 표시
- ⚡ **불규칙 주기 감지** — 표준편차 7일 이상 시 예측 숨김 (ACOG 기준)
- 🔒 **프라이버시 보호** — 기기 내 로컬 저장 (SharedPreferences), 외부 서버 전송 없음

---

## 🔬 알고리즘 근거

| 알고리즘 | 근거 |
|---|---|
| 세션 분리 (14일 기준) | Baird et al. — 황체기 최소 10~12일 |
| 평균 주기 (21~35일 정상 범위) | WHO 정상 주기 기준 |
| 가임기 (배란일 -5일 ~ +1일) | Wilcox et al. (1995), NEJM 333:1517 |
| 불규칙 주기 감지 (표준편차 7일↑) | ACOG 월경 주기 진단 가이드라인 |

> ⚠️ 이 앱의 예측은 통계적 추정값입니다. **피임 수단으로 절대 사용하지 마세요.**  
> 임신·피임 계획은 반드시 산부인과 전문의와 상담하세요.

---

## 🛠 기술 스택

- **Framework**: Flutter 3.x (Dart 3)
- **State Management**: StatefulWidget
- **Local Storage**: SharedPreferences
- **Calendar UI**: table_calendar ^3.0.9
- **Date Format**: intl ^0.18.1

---

## 📂 프로젝트 구조

```
lib/
├── main.dart
├── models/
│   └── cycle_model.dart       # 핵심 알고리즘
├── services/
│   └── storage_service.dart   # 로컬 저장
├── screens/
│   └── home_screen.dart       # 메인 화면
├── widgets/
│   ├── status_card.dart       # 예측 정보 카드
│   └── legend_chip.dart       # 캘린더 범례
└── theme/
    └── app_theme.dart         # 디자인 테마
```

---

## 🚀 실행 방법

```bash
git clone https://github.com/gaeun73/period_tracker.git
cd period_tracker
flutter pub get
flutter run
```

**APK 빌드:**
```bash
flutter build apk --release
```

---

## 🤖 AI 활용 명시 (바이브코딩)

- **사용 LLM**: Claude Sonnet (Anthropic) — claude.ai
- **활용 범위**: 전체 Flutter 코드 설계 및 작성, 에러 디버깅, 의학 알고리즘 검증
- **프롬프트 전략**: 역할 부여(여성의학과 의사), 과학적 근거 기반 예측 조건 명시, 반복 피드백을 통한 점진적 개선

---

## 📚 참고문헌

1. Wilcox, A. J., Weinberg, C. R., & Baird, D. D. (1995). Timing of sexual intercourse in relation to ovulation. *The New England Journal of Medicine, 333*(23), 1517–1521.
2. American College of Obstetricians and Gynecologists. (2015). Menstruation in girls and adolescents (Committee Opinion No. 651). ACOG.
3. World Health Organization. (2011). Sexual and reproductive health: Standard days method. WHO.

---

## 👩‍💻 개발자

소프트웨어융합과 2학년 김가은  
2025 파이썬 프로그래밍 기말 과제
