# growth-lab 설계 스펙

- 날짜: 2026-07-06
- 상태: 승인됨 (효주님, 2026-07-06)
- 형태: Claude Code 풀 플러그인 (커맨드 + 스킬 + 서브에이전트)

## 1. 개요

**growth-lab**은 초보 1인 앱 개발자가 "버려진 앱 + 총 7만원(일 1만원) 광고 예산"으로
실사용자를 획득하고 activation funnel을 검증하는 7일 챌린지를 **처음부터 끝까지 동반**하는
Claude Code 플러그인이다.

챌린지 한 사이클: 광고 소재 작성 → 캠페인으로 유저 획득 → 실사용 데이터 분석 → 리텐션 측정.
수익화는 목표가 아니다. 목표는 사용자가 저비용으로 실유저를 얻고, activation funnel
데이터를 실제로 눈으로 확인하며, paid 마케팅 용어·전환 추적·캠페인 운영을 몸으로 배우는 것.

### 지원 범위

챌린지 시작 시 **트랙을 선택**한다: **모바일 앱** 또는 **웹앱(홈페이지/웹서비스)**.

| 축 | 모바일 앱 트랙 | 웹앱 트랙 |
|---|---|---|
| 광고 | Android: Google Ads UAC / iOS: Meta 광고 | Google Ads 검색·Performance Max |
| 전환 추적 | Firebase / Facebook SDK | GA4 + gtag(Google Ads 전환 태그) |
| 스택 | React Native, Flutter, Swift, Kotlin | Next.js/React 등 웹 스택 전반 |
| 분석 툴 | Mixpanel, Amplitude (모바일 SDK) | Mixpanel, Amplitude (JS SDK) + GA4 |
| 핵심 지표 | 설치·CPI·activation | 클릭·CPC·방문·CVR·activation |

공통:

| 축 | 지원 |
|---|---|
| 데이터 입력 | 붙여넣기(텍스트/스크린샷/CSV) 기본 + 선택 API 연동: Mixpanel(제품 지표)·Meta Marketing API(광고 지표) (하이브리드) |
| 언어 | 가이드·대화 한국어 / 광고 카피·스토어/랜딩 문구 영어 |

웹앱 트랙 차별점: 에이전트가 **라이브 홈페이지를 직접 열어 분석**(WebFetch/Playwright)해
페이지 구조·CTA·가입 흐름을 파악하고, activation 이벤트 정의와 이벤트 삽입 지점을
코드 레벨로 제안한다.

### 정책 가드

- 에이전트는 광고비 결제·캠페인 게시 등 **돈이 나가는 행동을 절대 대신 실행하지 않는다.**
  콘솔 조작은 항상 화면 단위 가이드로 안내하고 사용자가 직접 클릭한다.
- API 시크릿(토큰·키)은 상태 파일에 저장하지 않고 환경변수로 안내한다.
- 외부 게시(GitHub 공개 등)는 효주님 승인 후 진행한다.

## 2. 사용자 여정

사용자는 **자기 앱 레포에서** 플러그인을 실행한다.

```
/growth-lab:start      트랙 선택(모바일 앱 / 웹앱)
                       → 인터뷰(제품 설명·플랫폼/사이트·스택·분석툴·예산·기간)
                       → [웹앱] 라이브 홈페이지 열어 구조·CTA·가입 흐름 분석
                       → activation 이벤트 정의(+이유, 1인 1회 집계 설계)
                       → 예산 타당성 계산 (사전 추정)
                       → 상세 계획서 + 영문 광고 소재 생성
                       → .growth/ 상태 파일 생성
/growth-lab:implement  레포 스택 감지 → SDK 설치·이벤트 로깅 코드 직접 구현
                       ([웹앱] gtag/GA4 + Mixpanel·Amplitude JS, 이벤트 삽입)
/growth-lab:console    콘솔 세팅을 화면 단위 체크리스트로 안내
                       (모바일: Firebase↔Google Ads 연동·전환 가져오기 / Meta·FB SDK,
                        웹: GA4↔Google Ads 전환 연결, 검색/PMax 캠페인 세팅,
                        공통: Mixpanel/Amplitude 퍼널·리텐션 차트 만들기)
                       완료 항목은 상태 파일 체크리스트에 반영
/growth-lab:daily      D1~D7 매일: 지표 수집(붙여넣기 또는 Mixpanel·Meta API)
                       → campaign-analyst 분석 → D4 분기 판단 → 다음 액션
/growth-lab:review     캠페인 종료 후: 퍼널 이탈·리텐션 분석 → 회고 리포트
                       → 다음 사이클(미국 타깃 + BM) 견적 제언
```

자연어 진입("오늘 광고 데이터 봐줘")도 지원: 스킬(SKILL.md)이 상태 파일의 `phase`를
읽어 맞는 커맨드 절차로 라우팅한다.

## 3. 플러그인 구조

```
growth-lab/
├── .claude-plugin/
│   └── plugin.json                  # 플러그인 메타 (이름·버전·설명)
├── commands/
│   ├── start.md                     # /growth-lab:start
│   ├── implement.md                 # /growth-lab:implement
│   ├── console.md                   # /growth-lab:console
│   ├── daily.md                     # /growth-lab:daily
│   └── review.md                    # /growth-lab:review
├── skills/
│   └── growth-lab/
│       ├── SKILL.md                 # 자연어 트리거 라우터: 상태 파일 읽고 단계 판단
│       └── references/
│           ├── glossary.md          # CPI·CPA·tCPA·UAC·ROAS 등 마케팅 용어 (초보용)
│           ├── activation-design.md # activation 이벤트 정의 원칙, 1인 1회 집계 설계
│           ├── budget-math.md       # 지역별 CPI 벤치마크, 표본 크기·예산 타당성 계산 로직
│           ├── android-google-ads.md# UAC 캠페인 생성, Firebase↔Ads 연동, 전환 가져오기
│           ├── ios-meta.md          # Meta 광고 관리자 + Facebook SDK App Events 경로
│           ├── web-google-ads.md    # [웹] 검색/PMax 캠페인, GA4↔Ads 전환 연결, 랜딩 분석 체크포인트
│           ├── sdk-recipes.md       # 스택별(RN/Flutter/Swift/Kotlin) SDK 설치·로깅 코드
│           ├── web-sdk-recipes.md   # [웹] gtag/GA4 + Mixpanel·Amplitude JS 설치·이벤트 코드
│           ├── analytics-dashboards.md # Mixpanel/Amplitude 퍼널·리텐션 차트 (화면 단위)
│           ├── ad-creatives.md      # 광고 소재 가이드 + 영문 카피 예시 패턴
│           ├── daily-ops.md         # D1~D7 운영 플레이북, D4 분기 룰, 미달 대응 시나리오
│           ├── retention-review.md  # 리텐션 해석·회고 리포트 템플릿, 다음 사이클 제언
│           └── api-integration.md   # 선택 API 연동: Mixpanel(제품 지표) + Meta Marketing
│                                    #   API(광고 지표, Graph API insights) — 시크릿 보관 포함
├── agents/
│   └── campaign-analyst.md          # 일일 지표 파싱·해석 전담 서브에이전트
├── README.md                        # 설치법 + 챌린지 소개 (GitHub 공개용)
└── docs/superpowers/specs/          # 설계 문서 (이 파일)
```

### 설계 원칙: 얇은 라우터 + 지연 로드

- 커맨드 파일과 SKILL.md 본문은 짧게 유지하고, "현 단계에 맞는 references 문서를
  읽어라"만 지시한다.
- 예: `/growth-lab:daily`는 `daily-ops.md` + 상태 파일만 로드한다. Android 사용자
  세션에서 `ios-meta.md`는 로드하지 않는다.
- 로직의 단일 소스는 커맨드 파일이다. SKILL.md는 자연어 진입 시 상태 파일을 보고
  해당 커맨드 절차로 위임하는 라우터일 뿐, 절차를 중복 기술하지 않는다.

### campaign-analyst 서브에이전트

`/growth-lab:daily`에서 호출. 입력(붙여넣은 텍스트·스크린샷·CSV 또는 API 조회 결과)을
표준 지표 셋으로 정규화하고, 상태 파일의 룰과 비교해 구조화된 판단을 반환한다.
메인 대화 컨텍스트를 어지럽히지 않고 분석 품질을 일정하게 유지하는 것이 목적.

## 4. 상태 관리

상태는 **사용자 앱 레포 안** `.growth/` 폴더에 파일로 저장한다.
(앱마다 챌린지가 독립적이고, git으로 이력이 남고, 세션이 바뀌어도 이어지므로)

```
<사용자 앱 레포>/.growth/
├── challenge.yaml      # 단일 진실 소스
├── plan.md             # /start가 생성한 상세 계획서 (광고 소재 포함)
├── logs/d1.md ~ d7.md  # 일일 체크인: 입력 지표 + 분석 + 결정
└── report.md           # /review가 생성한 최종 회고 리포트
```

### challenge.yaml 스키마 (핵심 필드)

```yaml
track: app | web                   # 트랙: 모바일 앱 vs 웹앱
app: { name, description, store_url }   # [web] store_url 대신 site_url
platform: android | ios            # [app 전용] google-ads 경로 vs meta 경로 결정
stack: react-native | flutter | swift | kotlin | nextjs | react | ...  # 웹은 자유 기술
analytics: mixpanel | amplitude    # [web] + ga4 병행 (전환 추적용 기본 포함)
activation:
  event: <이벤트명>                 # 예: workout_unlock_first
  rationale: "..."                 # 왜 이 이벤트인지
budget: { daily_krw: 10000, total_krw: 70000 }
schedule: { start_date, end_date }
phase: setup | implementing | console | live | done   # 라우팅 기준
checklist:                         # 콘솔 세팅 진행 상황
  firebase_linked: false
  conversion_imported: false
  dashboard_created: false
  # ... 플랫폼별 항목
assumptions:                       # 사전 추정 → 실측으로 갱신
  cpi_range: [0.1, 0.5]            # USD
  activation_rate_range: [0.1, 0.3]
campaign:
  d4_rule: { threshold: 10, metric: daily_activations }
  bid_strategy: install_volume | in_app_action   # D4 분기 결과 기록
api:                               # 시크릿 자체는 저장하지 않음 (환경변수 안내)
  mixpanel_configured: false       # 제품 지표 자동 조회
  meta_configured: false           # [iOS/Meta] 광고 지표 자동 조회 (Graph API insights)
```

### 시크릿·공개 안전

- API 키·토큰은 `.growth/`에 절대 쓰지 않는다. 환경변수 사용을 안내한다.
- `/start` 시 `.growth/`를 `.gitignore`에 넣을지 사용자에게 선택시킨다
  (공개 레포일 수 있으므로).

## 5. 핵심 데이터 흐름

### 일일 체크인 (`/growth-lab:daily`)

1. **입력 수집** — 사용자가 Google Ads·Firebase·Mixpanel 화면의 숫자/스크린샷을
   붙여넣거나(CSV 내보내기 파일도 지원), 선택 API가 설정돼 있으면 에이전트가 직접 조회:
   - Mixpanel API — activation 이벤트 수 등 제품 지표
   - Meta Marketing API — [iOS/Meta] 지출·클릭·설치 등 광고 지표
     (Graph API `act_<계정ID>/insights`, `ads_read` 시스템 사용자 토큰.
      Google Ads API와 달리 개발자 토큰 심사가 없어 1인 개발자도 세팅 가능)
2. **정규화** — campaign-analyst가 파싱해 트랙별 표준 지표 셋으로 변환:
   - [app] 지출, 설치 수, CPI, activation 수, activation rate
   - [web] 지출, 클릭, CPC, 방문(세션), 가입/activation 수, CVR
3. **판단** — `challenge.yaml`의 룰과 비교:
   - **D4 분기**: 직전 3일 activation 일평균 ≥ 10건이면 입찰 전략 전환 가이드
     ([app] "설치 수 최대화 → 인앱 액션 최적화" / [web] "클릭 최대화 → 전환수
     최대화·tCPA"). 미만이면 대응 시나리오 판단(소재·키워드 교체 / 타깃 확대 /
     activation 정의 재검토)
   - **이상 신호 우선 경고**: 지출 급증, 설치 0, 전환 미집계
   - **예산 재보정**: 실측 CPI로 assumptions 갱신 + 페이스 재계산
     (아래 "예산 타당성 계산기" 참조)
4. **기록** — `logs/dN.md`에 지표·분석·결정 기록, 다음 액션 제시

### 예산 타당성 계산기 (3개 지점)

`budget-math.md`에 트랙별 벤치마크와 계산 로직을 담는다:
- [app] 지역별 CPI (전 세계 저CPI 국가 $0.1~0.5, 미국 $1.5~4 등)
- [web] 지역별 CPC (저CPC 국가 $0.05~0.3, 미국 $1~3+ 등) + 방문→activation CVR 가정

1. **`/start` 사전 추정** — 예산·CPI 가정으로 설치 수·activation 수 범위를 계산하고,
   **이 예산으로 검증 가능한 것 vs 불가능한 것**을 정직하게 명시한다.
   기준: 퍼널 단계당 최소 전환 30~50건, UAC 학습에 일 전환 10건.
   미달 시 예산 증액 또는 기간 연장 대안을 제시한다.

   예시 출력:
   ```
   일 1만원 × 7일 = 7만원 (~$50)
   예상 CPI $0.1~0.5 → 총 설치 100~500건 (일 14~70건)
   activation rate 가정 10~30% → 일 activation 1.4~21건
   → D4 분기 기준(일 10건)은 rate÷CPI ≥ 1.4일 때만 달성 (예: CPI $0.20 이하 + rate 30%)
   → 검증 가능: activation funnel 이탈 지점, 대략적 D1 리텐션
   → 검증 불가: D7+ 리텐션 통계 신뢰도, 국가별 세그먼트 비교 (표본 부족)
   ```

2. **`/daily` 실측 재보정** — D1~D2 실측 CPI가 나오면 추정치를 갱신하고
   "현 페이스로 총 설치 ~N건, D4 기준 달성하려면 일 예산 X원 또는 기간 Y일" 재계산.

3. **`/review` 다음 사이클 견적** — 실측 activation rate·리텐션 기반으로
   미국 타깃 + BM(인앱구독/광고) 시나리오의 필요 예산·기간·기대 CPA를 역산.

## 6. 콘텐츠 전략

- **정확성**: references의 콘솔 가이드는 작성 시점에 웹 리서치로 최신 UI 기준 작성.
  콘솔 UI는 자주 바뀌므로 각 문서에 폴백 지시를 포함:
  "화면이 다르면 메뉴 이름으로 검색하라 + 에이전트가 웹 검색으로 보완하라."
- **신선도 표기**: 각 콘솔 가이드 문서에 `최종 검증: YYYY-MM` 표기.
- **초보자 기준**: 용어는 glossary.md로 즉시 참조 가능하게 하고, 콘솔 가이드는
  클릭 단위("좌측 메뉴 → 도구 및 설정 → 전환")로 기술한다.

## 7. 검증 계획

1. **시나리오 드라이런** — 템플릿의 예시 앱 3종(푸시업 스크린락 RN+Mixpanel /
   AI 저널 Flutter+Amplitude / 냉장고 레시피 Swift+Mixpanel) + 웹앱 1종
   (Next.js SaaS 랜딩+Mixpanel)으로 각 커맨드를 끝까지 실행:
   인터뷰 → (웹은 홈페이지 분석 포함) → 계획서 → 상태 파일 생성이 도는지 확인.
2. **판단 픽스처** — `/daily`에 샘플 지표 3케이스(정상 / D4 기준 미달 / 이상 신호)를
   붙여넣고 판단이 daily-ops.md의 룰과 일치하는지 확인.
3. **트리거 평가** — skill-creator 평가 도구로 자연어 트리거 정확도 확인.

## 8. 배포

- GitHub 공개 레포. README에 챌린지 소개·준비물(출시된 영문 UI 앱, Claude Code 구독,
  일 예산 1만원)·설치법·예상 비용 명시.
- Claude Code 플러그인 마켓플레이스 등록 가능한 `plugin.json` 규격 준수.
- 실제 GitHub 게시는 효주님 승인 후.

## 9. 범위 밖 (YAGNI)

- Google Ads API 자동 연동 (개발자 토큰 승인 장벽 — 초보 대상과 불일치)
- 수익화(BM) 설계·운영 — 회고의 "다음 사이클 견적"으로만 언급
- 웹 서비스화, 다국어 가이드(한국어 외), Amplitude API 연동(v1은 Mixpanel만)
- 광고 이미지·영상 자동 생성 (카피와 소재 가이드까지만)
