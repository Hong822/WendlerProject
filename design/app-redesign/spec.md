# 앱 전체 리디자인 스펙 (app-redesign)

대상: 스플래시, 온보딩 6단계, 홈, 트레이닝, 기록(목록/상세), 설정.
공통: 한국어 UI, 숫자는 tabular figures(고정폭 숫자), 최소 터치 영역 48dp, 360dp 폭에서 오버플로 없음.
공통 상태: 로딩(CircularProgressIndicator 중앙), 빈 상태(아이콘 + 한 줄 안내), 입력 에러(필드 아래 error 색 메시지), 비활성 버튼(onSurface 38%).

---

## 시안 A · Iron Dark (추천)

### 색 (ColorScheme, Brightness.dark)
| 역할 | 값 | 용도 |
|---|---|---|
| surface (배경) | #0E0F12 | Scaffold |
| surfaceContainer | #17191E | 카드 |
| surfaceContainerHigh | #20232A | 칩, 스테퍼 버튼 |
| outlineVariant | #2C3038 | 구분선, 비활성 진행바 |
| primary | #D4FF3A (라임) | 주 버튼, 현재 진행, PR 강조 |
| onPrimary | #0E0F12 | 주 버튼 글자 |
| onSurface | #F2F3F5 | 본문 |
| onSurfaceVariant | #8B9099 | 보조 텍스트, 라벨 |
| error | #FF5A5F | 에러 |
원판 색(ThemeExtension `PlateColors`): 25 #E5484D, 20 #3B82F6, 15 #F5C518, 10 #F2F3F5, 5 #22C55E, 2.5/1.25 #8B9099.

### 타이포
- 화면 제목/질문: 24~26sp, w900
- 섹션 라벨: 11sp, w700, letterSpacing 0.08em, onSurfaceVariant
- 트레이닝 무게: 72sp w800 (FittedBox로 축소 허용), 반복수 22sp w700
- 숫자 전부 `FontFeature.tabularFigures()`

### 컴포넌트
- 주 버튼: FilledButton, 높이 56, radius 16, primary 배경, 하단 고정.
- 보조 버튼: OutlinedButton, outlineVariant 테두리.
- 카드: elevation 0, surfaceContainer, radius 18, padding 16.
- 칩: ChoiceChip, 선택 시 primary/onPrimary, 기본 surfaceContainerHigh, 모양 stadium, 체크 아이콘 없음.
- 진행바(주차/온보딩): 세그먼트형 막대(높이 6, gap 4), 완료=primary, 현재=primary 40%, 남음=outlineVariant.

### 화면
- **스플래시**: 일러스트 제거. 중앙에 "5/3/1" 워드마크(라임) + 부제 "Wendler 트레이닝 로그", 하단 주 버튼(설정 완료 여부에 따라 "시작하기"/"초기 설정 시작").
- **온보딩**: 상단 ← + "n / 6", 세그먼트 진행바, 큰 질문 텍스트(좌측 정렬), 입력 영역, 하단 고정 "다음". 일러스트/원색 배경 제거. 커스텀 숫자패드 제거(시스템 숫자 키보드 사용). 성별·보조프로그램은 큰 선택 카드(설명 포함), 운동순서는 탭 순서 번호 배지.
- **홈**: AppBar(워드마크 "5/3/1", 기록·설정 아이콘). 진행 카드(사이클 라벨, 주차 제목, 4주 세그먼트, 이번 주 종목 체크) → 종목 칩 → 플랜 카드(종목명 + TM, 섹션별 세트, PR 행은 primary 강조) → 하단 고정 주 버튼 "▶ {종목} 시작". 진행 중 세션이 있으면 플랜 위에 primary 테두리 카드(이어하기/처음부터/삭제).
- **트레이닝**: AppBar(✕, "종목 · 주차", n/N), 얇은 진행바. 중앙 정렬: 세트 라벨(primary, 대문자 라벨 스타일) → 무게 72sp → "× 반복 · TM%" → 원판 막대(크기/색 구분) → AMRAP이면 원형 −/+ 스테퍼와 e1RM → 휴식 카드(원형 링 + mm:ss + "+30초"/"건너뛰기") → 하단 [건너뛰기(Outlined) | ✓ 세트 완료(Filled)]. 세트 목록은 하단 "전체 세트" 바텀시트로 이동(기본 화면은 집중 모드).
- **기록**: 칩 필터. 전체 선택 시 종목별 최고 e1RM 2×2 그리드, 종목 선택 시 큰 수치 + 증감 + 영역 그래프(primary 그라데이션). 세션 카드 목록(날짜 굵게, e1RM 우측, 메타 한 줄).
- **설정**: 섹션 라벨 스타일 통일, ListTile on surface, 위험 항목 error 색.

---

## 시안 B · Clean Light

### 색 (ColorScheme, Brightness.light, 다크는 seed 기반 자동)
| 역할 | 값 |
|---|---|
| surface | #F6F7F9 |
| surfaceContainerLowest(카드) | #FFFFFF (+ 1px #EEF0F3 테두리) |
| primary | #1E2A44 (네이비) |
| primaryContainer | #E6EBF5 |
| tertiary (강조) | #FF6A3D (코랄) |
| tertiaryContainer | #FFE9E1 / onTertiaryContainer #C2410C |
| onSurface | #151A23 |
| onSurfaceVariant | #6B7280 |
| outlineVariant | #E3E6EB |

### 구조
- 하단 NavigationBar(홈/기록/설정) — 트레이닝 화면은 전체 화면 push(내비 숨김).
- 홈: 날짜 + "오늘의 운동" 헤더, 네이비 진행 카드(종목 4칸, 현재 종목 코랄), 플랜 카드(PR 행 코랄 배경), 주 버튼.
- 트레이닝: 상단 코랄 휴식 배너, 중앙 카드(무게 54sp, 원판 텍스트 칩, 스테퍼), 아래 세트 목록 일부, 하단 코랄 "세트 완료".
- 기록: 상단 종목별 e1RM 2×2 타일, 선 그래프(네이비 + 마지막 점 코랄), 세션 리스트.
- 온보딩: 선형 진행바 + "n단계 / 6", 아이콘 타일 + 제목, 입력은 카드 안 리스트형.

---

## 결정 필요 항목
1. 시안 A / B (또는 조합)
2. 테마 모드: 다크 고정 / 라이트 고정 / 시스템 따라가기(두 테마 모두 구현)
3. 트레이닝 화면 세트 목록: 바텀시트로 숨김(A) / 화면에 항상 표시(B)
4. 온보딩 숫자 입력: 시스템 키보드만 / 기존 커스텀 숫자패드 유지
