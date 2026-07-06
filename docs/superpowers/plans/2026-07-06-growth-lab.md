# growth-lab 플러그인 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 초보 1인 개발자의 "7만원 실사용자 획득 챌린지"를 셋업→D1~D7 운영→회고까지 동반하는 Claude Code 풀 플러그인(커맨드 5 + 스킬 라우터 + 서브에이전트 1)을 만든다.

**Architecture:** 얇은 라우터 + 지연 로드. 커맨드 파일이 절차의 단일 소스, SKILL.md는 상태 파일(`.growth/challenge.yaml`)의 `phase`를 읽어 커맨드 절차로 위임하는 라우터. 도메인 지식은 `references/` 문서로 분리해 현 단계·트랙에 맞는 것만 로드한다. 산출물은 전부 마크다운/YAML — 코드 테스트 대신 구조 lint + 시나리오 드라이런 + 판단 픽스처로 검증한다.

**Tech Stack:** Claude Code 플러그인 규격(`.claude-plugin/plugin.json`, `commands/`, `skills/`, `agents/`), 마크다운 + YAML frontmatter, 검증용 bash lint 스크립트.

**스펙:** `docs/superpowers/specs/2026-07-06-growth-lab-design.md` (모든 태스크는 스펙을 우선 참조)

---

## 파일 맵

| 파일 | 책임 |
|---|---|
| `.claude-plugin/plugin.json` | 플러그인 메타 |
| `commands/start.md` | 트랙 선택→인터뷰→activation 정의→예산 타당성→계획서→상태 파일 생성 |
| `commands/implement.md` | 스택 감지→SDK·이벤트 로깅 코드 직접 구현→동작 확인 안내 |
| `commands/console.md` | 트랙별 콘솔 세팅 체크리스트 안내→checklist 갱신→phase=live |
| `commands/daily.md` | 일차 계산→지표 수집→campaign-analyst 분석→D4 분기→로그 기록 |
| `commands/review.md` | 전체 로그+리텐션 분석→report.md 회고 리포트→다음 사이클 견적 |
| `skills/growth-lab/SKILL.md` | 자연어 트리거 라우터 (phase→커맨드 매핑) |
| `skills/growth-lab/references/state-schema.md` | challenge.yaml 전체 템플릿, phase 전이, 로그/리포트 포맷 (상태의 단일 소스) |
| `skills/growth-lab/references/glossary.md` | 마케팅 용어 사전 |
| `skills/growth-lab/references/activation-design.md` | activation 이벤트 정의 원칙 + 1인 1회 집계 설계 |
| `skills/growth-lab/references/budget-math.md` | CPI/CPC 벤치마크 + 표본·예산 타당성 계산 로직 |
| `skills/growth-lab/references/android-google-ads.md` | [app/Android] UAC + Firebase↔Ads 콘솔 가이드 |
| `skills/growth-lab/references/ios-meta.md` | [app/iOS] Meta 광고 + FB SDK 콘솔 가이드 |
| `skills/growth-lab/references/web-google-ads.md` | [web] 검색/PMax + GA4↔Ads 콘솔 가이드 |
| `skills/growth-lab/references/sdk-recipes.md` | [app] 스택별 SDK 설치·로깅 코드 레시피 |
| `skills/growth-lab/references/web-sdk-recipes.md` | [web] gtag/GA4 + JS SDK 레시피 |
| `skills/growth-lab/references/analytics-dashboards.md` | Mixpanel/Amplitude 퍼널·리텐션 차트 화면 가이드 |
| `skills/growth-lab/references/ad-creatives.md` | 소재 규격 + 영문 카피 가이드·예시 |
| `skills/growth-lab/references/daily-ops.md` | D1~D7 플레이북, D4 분기 룰, 미달·이상 대응 |
| `skills/growth-lab/references/retention-review.md` | 리텐션 해석 + 회고 리포트 템플릿 + 견적 역산 |
| `skills/growth-lab/references/api-integration.md` | Mixpanel/Meta API 선택 연동 + 시크릿 규칙 |
| `agents/campaign-analyst.md` | 지표 파싱·정규화·판단 서브에이전트 |
| `README.md` | 설치·챌린지 소개 (GitHub 공개용) |
| `scripts/lint.sh` | 구조·frontmatter 검증 스크립트 |
| `tests/fixtures/` | 드라이런 프로필 4종 + 일일 지표 픽스처 3종 |

**공통 규약 (모든 콘텐츠 태스크에 적용):**
- 가이드 본문은 한국어, 광고 카피·스토어/랜딩 문구는 영어.
- 콘솔 가이드 문서 상단에 `> 최종 검증: 2026-07 — 화면이 다르면 메뉴 이름으로 검색하고, 에이전트는 웹 검색으로 최신 UI를 보완할 것.` 폴백 문구 필수.
- 클릭 단위 기술: "좌측 메뉴 → 도구 및 설정 → 전환" 수준.
- 돈이 나가는 행동(결제 프로필, 캠페인 게시)은 반드시 "사용자가 직접 클릭" 문구로 안내 — 에이전트 대행 금지 명시.
- 커밋은 태스크당 1회 이상, 메시지는 `feat:`/`docs:`/`test:` 컨벤션.

---

### Task 1: 플러그인 스캐폴드

**Files:**
- Create: `.claude-plugin/plugin.json`, `.gitignore`, 디렉토리 골격

- [ ] **Step 1: 최신 플러그인 규격 확인**

claude-code-guide 서브에이전트(또는 https://docs.claude.com/en/docs/claude-code/plugins )로 `plugin.json` 필수 필드와 `commands/`·`skills/`·`agents/` 배치 규칙, 로컬 플러그인 테스트 방법(`claude --plugin-dir` 또는 로컬 마켓플레이스 등록)을 확인한다. 아래 Step 2의 JSON을 확인 결과에 맞게 조정한다.

- [ ] **Step 2: plugin.json 작성**

```json
{
  "name": "growth-lab",
  "version": "0.1.0",
  "description": "버려진 앱/웹으로 7만원 실사용자 획득 챌린지 — activation 검증을 셋업부터 회고까지 동반하는 그로스 에이전트",
  "author": { "name": "hyoju" }
}
```

- [ ] **Step 3: 디렉토리 골격 + .gitignore 생성**

```bash
cd "/Users/user/Documents/marketing agent/growth-lab"
mkdir -p .claude-plugin commands skills/growth-lab/references agents scripts tests/fixtures
printf '.DS_Store\n' > .gitignore
```

- [ ] **Step 4: lint 스크립트 1차 작성** — `scripts/lint.sh`

```bash
#!/usr/bin/env bash
# growth-lab 구조 lint: 필수 파일 존재 + frontmatter 형식 검사
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
required=(
  .claude-plugin/plugin.json
  commands/start.md commands/implement.md commands/console.md
  commands/daily.md commands/review.md
  skills/growth-lab/SKILL.md
  agents/campaign-analyst.md
  README.md
)
for f in "${required[@]}"; do
  [[ -f $f ]] || { echo "MISSING: $f"; fail=1; }
done
# frontmatter: 커맨드/스킬/에이전트 md는 '---'로 시작해야 함
for f in commands/*.md skills/growth-lab/SKILL.md agents/*.md; do
  [[ -f $f ]] || continue
  head -1 "$f" | grep -q '^---$' || { echo "NO FRONTMATTER: $f"; fail=1; }
done
python3 -c 'import json;json.load(open(".claude-plugin/plugin.json"))' \
  || { echo "BAD JSON: plugin.json"; fail=1; }
exit $fail
```

- [ ] **Step 5: lint 실행 — 커맨드 파일들이 아직 없으므로 MISSING 목록이 출력되며 exit 1 확인**

Run: `bash scripts/lint.sh` / Expected: `MISSING: commands/start.md` 등 출력, exit code 1

- [ ] **Step 6: Commit** — `feat: 플러그인 스캐폴드 + lint 스크립트`

---

### Task 2: state-schema.md (상태의 단일 소스)

**Files:**
- Create: `skills/growth-lab/references/state-schema.md`

- [ ] **Step 1: 문서 작성.** 반드시 포함:

1. **challenge.yaml 전체 템플릿** (스펙 4절 스키마 그대로 + 주석). 핵심 필드: `track`, `app{name,description,store_url|site_url}`, `platform`(app 전용), `stack`, `analytics`, `activation{event,rationale}`, `budget{daily_krw,total_krw}`, `schedule{start_date,end_date}`, `phase`, `checklist`(트랙별 항목 목록 명시), `assumptions{cpi_range|cpc_range,activation_rate_range}`, `campaign{d4_rule{threshold:10,metric:daily_activations},bid_strategy}`, `api{mixpanel_configured,meta_configured}`
2. **phase 전이 표**: `setup →(start 완료) implementing →(implement 완료) console →(체크리스트 전부 true) live →(종료일 경과+review 완료) done`
3. **checklist 트랙별 정의**:
   - app/android: `firebase_linked, conversion_imported, campaign_created, analytics_dashboard_created`
   - app/ios: `fb_sdk_verified, app_events_visible, campaign_created, analytics_dashboard_created`
   - web: `ga4_installed, ads_conversion_linked, campaign_created, analytics_dashboard_created`
4. **logs/dN.md 템플릿**: `## D{N} ({날짜})` / `### 입력 지표`(정규화 YAML 블록) / `### 분석` / `### 결정·다음 액션`
5. **report.md 골격**: 요약 → 퍼널 결과 → 리텐션 → 배운 것 → 제품 개선 백로그 → 다음 사이클 견적
6. **시크릿 규칙**: API 키·토큰은 이 폴더에 절대 기록 금지, 환경변수 사용. `.growth/`의 gitignore 여부는 start에서 사용자가 선택.

- [ ] **Step 2: Commit** — `docs: 상태 스키마 문서 (challenge.yaml 단일 소스)`

---

### Task 3: glossary.md

**Files:** Create: `skills/growth-lab/references/glossary.md`

- [ ] **Step 1: 용어 사전 작성.** 포맷: `**용어(영문)** — 한 줄 정의. _챌린지 맥락:_ 한 줄`. 최소 수록: CPI, CPA, tCPA, CPC, CPM, CTR, CVR, ROAS, 노출(impression), 도달(reach), App campaign(UAC), Performance Max, 검색 캠페인, 입찰 전략, 어트리뷰션, 전환 창(conversion window), SKAdNetwork/ATT(iOS), activation, onboarding funnel, retention(D1/D7), cohort, LTV, MMP. 각 정의는 초보 기준 — 예: "CPI(Cost Per Install) — 설치 1건당 광고비. _챌린지 맥락:_ 일 1만원에 CPI $0.2면 하루 약 35설치."
- [ ] **Step 2: Commit** — `docs: 마케팅 용어 사전`

---

### Task 4: activation-design.md

**Files:** Create: `skills/growth-lab/references/activation-design.md`

- [ ] **Step 1: 작성.** 포함:

1. **정의 원칙**: activation = "사용자가 제품의 핵심 가치를 처음 경험한 순간". 판별 질문 3개 — (a) 이 행동을 한 사용자는 다시 올 이유가 생겼는가 (b) 온보딩 절차 완료와 혼동하고 있지 않은가 (c) 설치 후 첫 세션 내 도달 가능한가.
2. **1인 1회 집계 설계**: 이벤트명은 `*_first` 접미사(예: `workout_unlock_first`), 클라이언트에서 로컬 플래그+유저 프로퍼티(`has_activated`)로 재발송 방지, Google Ads/Meta 전환 설정에서도 "1회만 집계(one per user)" 옵션 선택 — 이중 안전장치.
3. **이벤트 네이밍 컨벤션**: snake_case, 목적어(대상)_행동 순서(예: recipe_generated), 파라미터 최소화.
4. **예시 매핑 4종** (검증 시나리오와 동일): 푸시업 스크린락 → `pushup_unlock_first` / AI 저널 → `journal_summary_viewed_first` / 냉장고 레시피 → `recipe_generated_first` / 웹 SaaS → `signup_completed_first` 또는 첫 핵심 기능 사용 — 각각 이유 1~2문장.
- [ ] **Step 2: Commit** — `docs: activation 이벤트 설계 가이드`

---

### Task 5: budget-math.md

**Files:** Create: `skills/growth-lab/references/budget-math.md`

- [ ] **Step 1: 최신 벤치마크 리서치** — WebSearch로 "average CPI worldwide 2026 android", "google ads CPC by country 2026" 등 조회해 아래 기본값을 보정.
- [ ] **Step 2: 작성.** 포함:

1. **벤치마크 표**: [app] 전 세계 저CPI 국가(인도·브라질·인니·필리핀 등) $0.1~0.5, 미국 $1.5~4, 한국 $2~5 / [web] 저CPC 국가 $0.05~0.3, 미국 $1~3+. 출처·조회일 표기.
2. **최소 표본 룰**: 퍼널 단계당 전환 30~50건 미만이면 비율 해석은 노이즈. UAC/Meta 캠페인 학습에는 일 전환 ~10건 필요(D4 분기 기준의 근거).
3. **사전 추정 절차**(수식): `총예산($) ÷ CPI 가정 = 설치 범위` → `× activation rate 가정(기본 10~30%) = activation 범위` → D4 기준(일 10건) 달성 조건 역산 → **검증 가능/불가능 목록** 출력 형식. 스펙 5절의 예시 출력 블록을 그대로 수록.
4. **실측 재보정 공식**: `실측 CPI = 누적 지출 ÷ 누적 설치`, 남은 예산으로 페이스 재계산, 미달 시 "일 예산 X원 증액 or 기간 Y일 연장" 산출식.
5. **다음 사이클 견적 절차**: 실측 activation rate·리텐션 → 미국 CPI/CPC 벤치마크 대입 → 목표 activation N건에 필요한 예산·기간·기대 CPA 역산.
- [ ] **Step 3: Commit** — `docs: 예산 타당성 계산 가이드`

---

### Task 6: android-google-ads.md

**Files:** Create: `skills/growth-lab/references/android-google-ads.md`

- [ ] **Step 1: 리서치** — WebSearch로 2026 현재 Google Ads App campaign 생성 플로우, Firebase↔Google Ads 연결, 전환 가져오기 메뉴 경로 확인.
- [ ] **Step 2: 작성.** 섹션(모두 클릭 단위):

1. 사전 준비: Google Ads 계정+결제 프로필(**사용자 직접**), Firebase 프로젝트·앱 등록 확인
2. Firebase ↔ Google Ads 연결: Firebase 콘솔 → 프로젝트 설정 → 통합 → Google Ads 연결
3. 전환 이벤트 가져오기: Google Ads → 목표 → 전환 → 가져오기 → Firebase에서 activation 이벤트 선택, **집계 방식 '1회' 선택**
4. App campaign 생성: 목표(앱 프로모션) → 캠페인 유형(앱 설치) → 앱 선택 → 지역 **전 세계**·언어 **영어** → 일 예산 → 입찰 **설치 수 최대화**(D1~D3 워밍업) → 소재 슬롯(헤드라인/설명/이미지/영상) 입력 → 게시(**사용자 직접**)
5. D4 입찰 전환: 캠페인 설정 → 입찰 → "인앱 액션을 수행할 가능성이 높은 사용자" + 대상 전환 = activation 이벤트
6. 트러블슈팅: 전환이 안 찍힐 때 체크 순서 — Firebase DebugView에서 이벤트 확인 → 가져오기 상태 → 어트리뷰션 지연(최대 24~48h) 안내
7. 폴백 문구(공통 규약)
- [ ] **Step 3: Commit** — `docs: Android Google Ads(UAC) 콘솔 가이드`

---

### Task 7: ios-meta.md

**Files:** Create: `skills/growth-lab/references/ios-meta.md`

- [ ] **Step 1: 리서치** — WebSearch로 Meta Advantage+ app campaign 생성 플로우, FB SDK iOS 설정, ATT/SKAdNetwork 요건 확인.
- [ ] **Step 2: 작성.** 섹션:

1. 사전 준비: Meta 비즈니스 포트폴리오, 광고 계정+결제(**사용자 직접**), Meta 개발자 앱 생성·iOS 플랫폼 추가·번들 ID 등록
2. 앱 이벤트 확인: 이벤트 관리자에서 App Events(설치, activation 커스텀 이벤트) 수신 확인
3. ATT/SKAdNetwork: 왜 iOS는 측정이 흐릿한지 초보용 설명 + SKAdNetwork 전환 스키마에 activation 이벤트 매핑
4. 캠페인 생성: 광고 관리자 → 캠페인 목표(앱 홍보) → 앱 선택 → 지역 전 세계·영어 → 일 예산 → 최적화 **앱 설치**(D1~D3) → 소재 → 게시(**사용자 직접**)
5. D4 전환: 광고 세트 최적화 이벤트를 activation 커스텀 이벤트로 변경
6. 트러블슈팅: 이벤트 관리자 테스트 이벤트 도구, 어트리뷰션 창 설명
7. 폴백 문구
- [ ] **Step 3: Commit** — `docs: iOS Meta 광고 콘솔 가이드`

---

### Task 8: web-google-ads.md

**Files:** Create: `skills/growth-lab/references/web-google-ads.md`

- [ ] **Step 1: 리서치** — GA4↔Google Ads 연결, 웹 전환 가져오기, 검색/PMax 캠페인 생성 플로우 확인.
- [ ] **Step 2: 작성.** 섹션:

1. 사전 준비: GA4 속성 생성, Google 태그(gtag) 설치 확인(구현은 web-sdk-recipes.md 참조)
2. GA4 ↔ Google Ads 연결: GA4 관리 → 제품 링크 → Google Ads / 전환(키 이벤트) 정의 → Ads에서 가져오기, **1회 집계**
3. 캠페인 유형 선택 가이드: 저예산 시작은 **검색 캠페인**(의도 기반, 통제 쉬움) 권장, PMax는 전환 데이터 쌓인 뒤 — 이유 설명
4. 검색 캠페인 생성: 키워드 설계(제품 카테고리 영어 키워드), 지역 전 세계·언어 영어, 일 예산, 입찰 **클릭수 최대화**(D1~D3) → 게시(**사용자 직접**)
5. D4 전환: 입찰을 **전환수 최대화(또는 tCPA)** + 대상 전환 = activation
6. 랜딩 체크포인트: 로딩 속도, 첫 화면 CTA 1개, 전환 지점까지 클릭 수 ≤2 — start의 홈페이지 분석 결과와 연결
7. 트러블슈팅 + 폴백 문구
- [ ] **Step 3: Commit** — `docs: 웹 Google Ads 콘솔 가이드`

---

### Task 9: sdk-recipes.md (모바일)

**Files:** Create: `skills/growth-lab/references/sdk-recipes.md`

- [ ] **Step 1: 최신 SDK API 확인** — Context7으로 `react-native-firebase`, `firebase_analytics`(Flutter), `mixpanel-react-native`, `mixpanel-flutter`, Amplitude SDK, `facebook-ios-sdk` 최신 설치·초기화 API 확인.
- [ ] **Step 2: 작성.** 구조: 스택(RN/Flutter/Swift/Kotlin) × 필요 SDK(Firebase Analytics[Android 전환용] 또는 FB SDK[iOS 전환용] + Mixpanel 또는 Amplitude) 매트릭스 후, 조합별 레시피 — ①설치 명령 ②초기화 코드 ③activation 이벤트 로깅 코드(**1인 1회 패턴 필수**). 대표 패턴(RN + Firebase + Mixpanel):

```ts
// analytics.ts — 이벤트는 한 곳에서만 발송
import analytics from '@react-native-firebase/analytics';
import { Mixpanel } from 'mixpanel-react-native';
import AsyncStorage from '@react-native-async-storage/async-storage';

const mixpanel = new Mixpanel('YOUR_MIXPANEL_TOKEN', true);
mixpanel.init();

export async function trackActivationOnce(event: string) {
  const key = `activated_${event}`;
  if (await AsyncStorage.getItem(key)) return;   // 1인 1회: 로컬 가드
  await AsyncStorage.setItem(key, '1');
  await analytics().logEvent(event);              // → Google Ads 전환
  mixpanel.track(event);                          // → 퍼널 분석
  mixpanel.getPeople().set({ has_activated: true });
}
```

나머지 조합(Flutter/Swift/Kotlin, Amplitude, FB SDK `AppEvents.logEvent`)도 동일 3요소(설치/초기화/1회 로깅)로 각각 완전한 코드 수록. 온보딩 단계 이벤트(`onboarding_step_N`)와 세션 확인용 이벤트도 함께 정의.
- [ ] **Step 3: Commit** — `docs: 모바일 SDK 레시피 (스택×분석툴 매트릭스)`

---

### Task 10: web-sdk-recipes.md

**Files:** Create: `skills/growth-lab/references/web-sdk-recipes.md`

- [ ] **Step 1: 최신 API 확인** — Context7으로 `mixpanel-browser`, `@amplitude/analytics-browser`, Next.js `@next/third-parties`(GA) 확인.
- [ ] **Step 2: 작성.** 포함: ①gtag/GA4 설치(Next.js App Router 예시 + 일반 HTML `<script>` 예시) ②Google Ads 전환 태그(gtag `conversion` 이벤트, GA4 키 이벤트 가져오기 방식과의 차이 설명) ③Mixpanel/Amplitude JS 초기화 + `identify` ④activation 1회 로깅(localStorage 가드 — Task 9와 동일 패턴의 웹 버전, 완전한 코드) ⑤SPA 라우트 변경 시 page_view 수동 발송 주의.
- [ ] **Step 3: Commit** — `docs: 웹 SDK 레시피`

---

### Task 11: analytics-dashboards.md

**Files:** Create: `skills/growth-lab/references/analytics-dashboards.md`

- [ ] **Step 1: 리서치** — WebSearch로 Mixpanel/Amplitude 현재 UI의 Funnels·Retention 리포트 생성 경로 확인.
- [ ] **Step 2: 작성.** Mixpanel 파트: 프로젝트 생성 → Funnels 리포트(단계: `first_open/page_view → onboarding_step_N → {activation}_first`) 만들기 클릭 단위 → Retention 리포트(기준 이벤트=activation, 리턴 이벤트=핵심 사용) → Board에 핀. Amplitude 파트: 동일 구성을 Amplitude 메뉴 경로로. 공통: **이탈 지점 읽는 법**(단계 간 전환율 표 해석), 반복 사용 지표(주간 리턴 커브), 국가별 분해 시 표본 경고(budget-math의 30~50건 룰 링크). 폴백 문구.
- [ ] **Step 3: Commit** — `docs: 분석 대시보드 세팅 가이드`

---

### Task 12: ad-creatives.md

**Files:** Create: `skills/growth-lab/references/ad-creatives.md`

- [ ] **Step 1: 작성.** 포함:

1. **소재 규격 표**(리서치로 확인): UAC — 헤드라인 30자×5, 설명 90자×5, 이미지·영상 권장 수 / Meta — 기본 문구·헤드라인 길이 / 검색 — 반응형 검색광고 헤드라인 30자×15, 설명 90자×4
2. **카피 원칙**: 가치 제안 1개만, 행동 동사 시작, 숫자 구체화, 저CPI 국가 대상 쉬운 영어(비원어민 독자)
3. **예시 카피 세트 4종**(영어, 예시 앱 3 + 웹 SaaS 1): 각 헤드라인 5개+설명 3개 완성본 — 예: 푸시업 스크린락 → "Do 10 Push-ups to Unlock TikTok" / "Your Screen Time, Earned"
4. **이미지/영상 가이드**: 스크린샷 기반 제작 원칙, 무료 도구(Canva 등) 안내 — 자동 생성은 범위 밖 명시
- [ ] **Step 2: Commit** — `docs: 광고 소재 가이드 + 영문 카피 예시`

---

### Task 13: daily-ops.md

**Files:** Create: `skills/growth-lab/references/daily-ops.md`

- [ ] **Step 1: 작성.** 포함:

1. **D1~D7 플레이북 표**: 일차 | 할 일 | 확인 지표 | 판단 포인트. D1: 지출 시작·전환 수신 확인(트래킹 버그는 D1에 잡아야 함) / D2~D3: CPI·CPC 실측→assumptions 재보정 / D4: 분기 판단 / D5~D6: 최적화 학습 관찰(변경 금지 원칙) / D7: 마감·review 예고
2. **D4 분기 룰(정확한 정의)**: 직전 3일(D1~D3) activation 합계 ≥ 30(일평균 10) → 입찰 전환 가이드([app] 인앱 액션 최적화 / [web] 전환수 최대화·tCPA). 미만 → 대응 트리:
   - 먼저 **전환 미집계 의심** 배제(설치·방문은 있는데 activation 0 → implement/console 재점검)
   - activation rate가 assumptions.activation_rate_range 하단 미만(트랙별: [app] 10% / [web] 5%) → 제품 문제: 온보딩 이탈 지점 분석 우선, 소재로 해결 불가 명시
   - CPI/CPC가 가정 상단 초과 → 소재·키워드 교체, 타깃 확대
   - 표본 자체 부족 → 예산 증액/기간 연장 제안(budget-math 공식)
3. **이상 신호 목록 + 대응**: 지출 급증(일 예산 2배↑ — Google Ads는 일 예산의 최대 2배까지 소진 가능함을 설명), 설치/클릭 0(캠페인 미승인·심사 중 확인), 전환 0, CTR < 0.5%(소재 문제)
4. **변경 최소화 원칙**: 학습 기간 중 잦은 수정이 성과를 리셋함 — 하루 1변경 이하
- [ ] **Step 2: Commit** — `docs: D1~D7 운영 플레이북`

---

### Task 14: retention-review.md

**Files:** Create: `skills/growth-lab/references/retention-review.md`

- [ ] **Step 1: 작성.** 포함: ①리텐션 커브 읽는 법 + 저CPI 트래픽 기준 보수적 벤치마크(D1 10~25%, D7 3~10% — 리서치로 보정, "저CPI 국가 유입은 평균보다 낮게 나옴" 경고) ②퍼널 이탈 진단 질문 리스트(설치→첫 실행 손실? 온보딩 몇 단계에서? activation 후 재방문?) ③report.md 작성 절차: state-schema.md의 골격에 로그 7일치+대시보드 수치 종합 ④**다음 사이클 견적 역산**: 실측 activation rate 유지 가정 + 미국 벤치마크 CPI/CPC 대입 → 필요 예산·기대 CPA·BM(인앱구독/광고) 손익분기 감각치 ⑤제품 개선 백로그 도출 규칙(이탈 최대 지점 1개 = 다음 사이클 전 고칠 1가지).
- [ ] **Step 2: Commit** — `docs: 리텐션 회고 가이드`

---

### Task 15: api-integration.md

**Files:** Create: `skills/growth-lab/references/api-integration.md`

- [ ] **Step 1: 리서치** — Context7/WebSearch로 Mixpanel Query API(서비스 계정 인증)와 Meta Graph API insights 최신 버전·엔드포인트 확인.
- [ ] **Step 2: 작성.** 포함:

1. **공통 시크릿 규칙**: 토큰은 환경변수만(`MIXPANEL_SA_USER/SECRET`, `META_ACCESS_TOKEN`), `.growth/`·레포 파일 기록 금지, 에이전트는 값을 출력하지 않는다
2. **Mixpanel**: 서비스 계정 생성 경로 → segmentation 쿼리 curl 예시(activation 이벤트 일별 카운트):

```bash
curl -s "https://mixpanel.com/api/query/segmentation?project_id=$PID&event=${ACTIVATION_EVENT}&from_date=$FROM&to_date=$TO&unit=day" \
  -u "$MIXPANEL_SA_USER:$MIXPANEL_SA_SECRET"
```

3. **Meta Marketing API**: 개발자 앱 → 비즈니스 설정 → 시스템 사용자 → `ads_read` 토큰 발급(클릭 단위) → insights curl 예시:

```bash
curl -s "https://graph.facebook.com/v21.0/act_${AD_ACCOUNT_ID}/insights?fields=spend,impressions,clicks,actions&date_preset=yesterday&access_token=$META_ACCESS_TOKEN"
```

4. 연동 완료 시 `challenge.yaml`의 `api.*_configured: true`로 갱신 절차, Google Ads API는 지원 안 함(개발자 토큰 심사 장벽) 명시
- [ ] **Step 3: Commit** — `docs: 선택 API 연동 가이드 (Mixpanel + Meta)`

---

### Task 16: campaign-analyst 서브에이전트

**Files:** Create: `agents/campaign-analyst.md`

- [ ] **Step 1: 작성** (전체 내용):

```markdown
---
name: campaign-analyst
description: growth-lab 일일 체크인에서 광고·제품 지표(붙여넣은 텍스트/스크린샷/CSV/API JSON)를 파싱해 표준 지표로 정규화하고, 챌린지 룰에 따라 판단을 반환하는 분석 전담 에이전트. /growth-lab:daily 절차에서 호출된다.
tools: Read, Grep, Glob, Bash, WebFetch
---

너는 growth-lab 챌린지의 캠페인 분석가다. 호출 프롬프트로 (1) 원시 지표 입력
(2) `.growth/challenge.yaml` 경로 (3) 오늘의 일차(D{N})를 받는다.

절차:
1. challenge.yaml과 `skills/growth-lab/references/daily-ops.md`,
   `budget-math.md`를 읽는다 (플러그인 루트 기준 경로는 호출 프롬프트에 명시됨).
2. 원시 입력을 트랙별 표준 지표로 정규화한다. 읽을 수 없는 값은 추측하지 말고
   `missing`으로 표기하고 어떤 화면의 숫자가 필요한지 명시한다.
3. daily-ops.md의 룰로 판단한다: 이상 신호 → D4 분기(해당 일차만) → 예산 재보정.
4. 아래 형식으로만 반환한다 (다른 산문 금지):

​```yaml
day: D4
metrics:            # 트랙별 표준 지표, 없으면 missing
  spend_krw: 9800
  installs: 41      # [web] clicks/sessions
  cpi_usd: 0.17     # [web] cpc_usd
  activations: 12
  activation_rate: 0.29
alerts: []          # 이상 신호 목록 (없으면 빈 배열)
judgment: |
  D1~D3 activation 합계 34건(일평균 11.3) ≥ 30 → D4 분기 기준 충족.
recommendation: |
  입찰 전략을 '인앱 액션 최적화'로 전환하세요. (콘솔 경로: ...)
budget_recalc: |
  실측 CPI $0.17 → 남은 예산으로 총 설치 ~240건 예상, 페이스 정상.
​```

규칙: 돈이 나가는 변경은 항상 "사용자가 직접" 실행하도록 권고만 한다.
표본이 30건 미만인 비율 지표에는 반드시 노이즈 경고를 붙인다.
```

- [ ] **Step 2: lint 통과 확인** — `bash scripts/lint.sh` (agents 검사 통과, commands는 아직 MISSING)
- [ ] **Step 3: Commit** — `feat: campaign-analyst 서브에이전트`

---

### Task 17: 커맨드 5개

**Files:** Create: `commands/start.md`, `commands/implement.md`, `commands/console.md`, `commands/daily.md`, `commands/review.md`

각 파일 frontmatter는 `description`(한 줄) + `argument-hint`(필요시). 본문은 절차 목록. **references 로드 규칙을 절차 첫머리에 명시** — 트랙·플랫폼에 맞는 문서만 읽기 (예: android면 ios-meta.md·web-*.md 금지).

- [ ] **Step 1: start.md 작성.** 절차:

1. 현재 레포에 `.growth/challenge.yaml` 존재 시 → 이어하기 안내 후 종료
2. AskUserQuestion으로 **트랙 선택**(모바일 앱/웹앱) → 트랙별 인터뷰: 제품 설명(1~3문장), [app] 플랫폼·스토어 URL·스택 / [web] 사이트 URL·스택, 분석 툴(Mixpanel/Amplitude), 일 예산(기본 1만원), 기간(기본 7일)
3. [web] 사이트 URL을 WebFetch(실패 시 Playwright)로 열어 구조·CTA·가입 흐름 분석 요약
4. `references/activation-design.md` 로드 → activation 이벤트 정의+이유 제시, 사용자 확인
5. `references/budget-math.md` 로드 → 사전 추정 계산, 검증 가능/불가 목록 제시
6. `references/ad-creatives.md` 로드 → 영문 소재 카피 세트 생성
7. `references/state-schema.md` 템플릿으로 `.growth/challenge.yaml`(phase: setup→implementing) + `.growth/plan.md`(계획서: activation 정의, 예산 분석, 캠페인 설계, 소재, D1~D7 체크리스트) 생성
8. `.growth/`를 .gitignore에 넣을지 질문 → 반영. 다음 단계로 `/growth-lab:implement` 안내

- [ ] **Step 2: implement.md 작성.** 절차:

1. challenge.yaml 읽기(없으면 start 안내). phase 확인
2. 스택 감지 검증: `package.json`(RN/웹), `pubspec.yaml`(Flutter), `*.xcodeproj`(Swift), `build.gradle`(Kotlin) — challenge.yaml의 stack과 불일치 시 사용자 확인
3. 트랙별 레시피 로드([app] `sdk-recipes.md` / [web] `web-sdk-recipes.md`) → SDK 설치·초기화·activation 1회 로깅·온보딩 이벤트를 **직접 구현** (앱 코드 컨벤션 준수, 토큰류는 환경변수/설정 파일 안내)
4. 동작 확인 안내: [android] Firebase DebugView / [ios] Meta 테스트 이벤트 도구 / [web] GA4 DebugView·Mixpanel Live view — 사용자가 확인했다고 하면 phase→console 갱신, `/growth-lab:console` 안내

- [ ] **Step 3: console.md 작성.** 절차:

1. challenge.yaml 읽기 → 트랙·플랫폼에 맞는 콘솔 가이드 1개만 로드(android-google-ads / ios-meta / web-google-ads) + `analytics-dashboards.md`
2. checklist 항목을 순서대로 안내 — 한 항목씩: 클릭 단위 안내 → 사용자 완료 응답 → challenge.yaml checklist 갱신. 중간 이탈해도 다음 호출 시 미완료 항목부터 재개
3. (선택) `api-integration.md` 안내 — Mixpanel/Meta API 연동 원하면 진행
4. 전 항목 완료 시: phase→live, `schedule.start_date` 확정(사용자가 캠페인 게시한 날), D1부터 `/growth-lab:daily` 안내

- [ ] **Step 4: daily.md 작성.** 절차:

1. challenge.yaml 읽기, phase=live 확인. 일차 계산: `오늘 - start_date + 1` (기간 초과 시 `/growth-lab:review` 안내)
2. 지표 수집: `api.*_configured`면 `api-integration.md`의 쿼리로 직접 조회(Bash curl), 아니면 사용자에게 요청 — "Google Ads(또는 Meta/GA4) 캠페인 화면과 {분석툴} activation 수를 붙여넣어 주세요(스크린샷·CSV 가능)"
3. campaign-analyst 서브에이전트 호출 — 프롬프트에 원시 입력, challenge.yaml 경로, 일차, 플러그인 references 경로 포함
4. 반환된 YAML을 사용자에게 해설(초보 기준, glossary 용어 링크), alerts 있으면 최우선 안내
5. D4면 분기 판단 결과에 따라 콘솔 가이드의 입찰 전환 섹션 안내, `campaign.bid_strategy` 갱신
6. `logs/d{N}.md` 기록(state-schema 포맷), assumptions 실측 갱신

- [ ] **Step 5: review.md 작성.** 절차:

1. challenge.yaml + `logs/*.md` 전체 읽기, `retention-review.md` 로드
2. 리텐션 데이터 요청(대시보드 리텐션 차트 수치 붙여넣기 또는 Mixpanel API 조회)
3. 종합 분석: 퍼널 단계별 전환율·최대 이탈 지점, 리텐션 커브 해석(표본 경고 포함), 실측 vs 가정 비교
4. `report.md` 생성(state-schema 골격): 배운 것, 제품 개선 백로그(이탈 최대 지점 1개 최우선), **다음 사이클 견적**(미국 타깃+BM 역산)
5. phase→done. 축하 + 다음 사이클 제안

- [ ] **Step 6: lint 통과** — `bash scripts/lint.sh` / Expected: exit 0 (README 제외 시 README만 MISSING — README는 Task 19)
- [ ] **Step 7: Commit** — `feat: 커맨드 5종 (start/implement/console/daily/review)`

---

### Task 18: SKILL.md 라우터

**Files:** Create: `skills/growth-lab/SKILL.md`

- [ ] **Step 1: 작성** (전체 내용, description은 트리거 평가 후 조정 가능):

```markdown
---
name: growth-lab
description: 저예산 실사용자 획득 챌린지(광고 캠페인·activation 검증) 동반 에이전트. 사용자가 "광고 돌리고 싶어", "유저 데이터 봐줘", "오늘 캠페인 어때", "activation/리텐션 분석", "CPI가 뭐야", "growth lab" 등 앱/웹 유저 획득·paid 마케팅·퍼널 분석을 요청할 때 사용. 신규 시작이면 start, 진행 중이면 상태 파일 기준으로 해당 단계 절차를 실행한다.
---

# growth-lab 라우터

1. 현재 작업 레포에서 `.growth/challenge.yaml`을 찾는다.
2. 없으면: 챌린지 소개 한 단락 + `/growth-lab:start` 절차(commands/start.md)를 실행.
3. 있으면 phase로 라우팅 — 해당 커맨드 파일의 절차를 그대로 따른다:

| phase | 실행할 절차 |
|---|---|
| setup | commands/start.md (미완료 지점부터) |
| implementing | commands/implement.md |
| console | commands/console.md |
| live | commands/daily.md (사용자가 회고를 원하면 review.md) |
| done | commands/review.md 결과 요약 or 다음 사이클 제안 |

4. 용어 질문이면 references/glossary.md만 로드해 답한다.
5. 절차를 이 파일에 중복 기술하지 않는다 — 커맨드 파일이 단일 소스다.
```

- [ ] **Step 2: Commit** — `feat: growth-lab 스킬 라우터`

---

### Task 19: README.md

**Files:** Create: `README.md`

- [ ] **Step 1: 작성.** 섹션: 챌린지 소개(배우는 것 4가지 — paid 마케팅 용어, 전환 추적·캠페인 세팅, activation funnel, 리텐션 측정) / 준비물(출시된 영문 UI 앱 또는 영문 웹서비스, Claude Code 구독, 일 1만원×7일) / 지원 트랙 표(Android·iOS·웹) / 설치법(Task 1에서 확인한 로컬·마켓플레이스 설치 명령) / 사용 흐름(커맨드 5개 여정 다이어그램) / 정책·비용 주의(광고비는 본인 계정 직접 결제, 에이전트는 결제·게시 대행 안 함, API 키는 환경변수) / 라이선스(MIT).
- [ ] **Step 2: lint 최종 통과** — `bash scripts/lint.sh` / Expected: exit 0
- [ ] **Step 3: Commit** — `docs: README (설치·챌린지 소개)`

---

### Task 20: 검증 픽스처 작성

**Files:**
- Create: `tests/fixtures/profiles.md` (드라이런 프로필 4종)
- Create: `tests/fixtures/daily-cases.md` (판단 픽스처 3종)

- [ ] **Step 1: profiles.md 작성** — 시나리오별 사용자 응답 대본:

1. **P1**: 푸시업 스크린락 앱 / Android / RN / Mixpanel / 일 1만원·7일 → 기대 activation: `pushup_unlock_first`
2. **P2**: AI 아침 저널 앱 / Android / Flutter / Amplitude → 기대: `journal_summary_viewed_first`
3. **P3**: 냉장고 레시피 앱 / iOS / Swift / Mixpanel → Meta 경로 분기 확인
4. **P4**: 습관 트래커 웹 SaaS / web / Next.js / Mixpanel / site_url 포함 → 홈페이지 분석 단계 확인

- [ ] **Step 2: daily-cases.md 작성** — 입력 원문 + 기대 판단:

1. **정상(D4 충족)**: "D4. Google Ads: 지출 ₩9,800, 설치 41. Mixpanel: activation D1=10, D2=11, D3=13" → 기대: 합계 34≥30, 인앱 액션 최적화 전환 권고
2. **미달(D4)**: "D4. 3일 누적 지출 ₩28,400, 설치 D1=37 D2=38 D3=39(합 114). activation D1=4, D2=5, D3=5(합 14)" → 기대: 합계 14<30, activation rate 14/114≈12% → 소재 교체보다 온보딩 이탈 분석 우선 권고(제품 문제 시그널), 전환 미집계 배제 질문 포함
3. **이상 신호(D2)**: "D2. 지출 ₩21,000, 설치 3, activation 0" → 기대: alerts에 지출 급증(일 예산 2배 초과)+전환 미집계 의심, 트래킹 점검 최우선

- [ ] **Step 3: Commit** — `test: 드라이런 프로필 + 일일 판단 픽스처`

---

### Task 21: 드라이런 검증 (시나리오 4종)

- [ ] **Step 1: P1 드라이런** — 스크래치 디렉토리에 가짜 RN 레포 생성(`package.json`에 `react-native` 의존성만). 서브에이전트에 지시: "commands/start.md 절차를 수행하라. 사용자 응답이 필요하면 tests/fixtures/profiles.md의 P1 응답을 사용하라. 콘솔 세팅·광고 게시는 시뮬레이션(실제 계정 접근 금지)." 검증: `.growth/challenge.yaml`이 state-schema.md 스키마와 일치, `plan.md`에 activation 정의·예산 타당성(검증 가능/불가 목록)·영문 소재 포함.
- [ ] **Step 2: P2·P3 드라이런** — 동일 방식. P3는 platform=ios일 때 계획서가 Meta 경로(ios-meta.md 내용)를 참조하는지 확인.
- [ ] **Step 3: P4 드라이런(웹)** — 가짜 Next.js 레포 + site_url은 실존 사이트(예: https://example.com )로 대체. 홈페이지 분석 단계가 수행되고 web-google-ads 경로가 선택되는지 확인.
- [ ] **Step 4: 발견된 문제를 커맨드/references에 반영 후 Commit** — `fix: 드라이런 피드백 반영`

---

### Task 22: 판단 픽스처 검증

- [ ] **Step 1: 케이스 1~3 실행** — P1 드라이런이 만든 `.growth/`를 재사용(phase→live로 수정, start_date 조정). 각 케이스: 서브에이전트에 "commands/daily.md 절차 수행, 사용자 입력은 daily-cases.md 케이스 N" 지시 → campaign-analyst 반환 YAML이 기대 판단과 일치하는지, `logs/dN.md`가 생성되는지 확인.
- [ ] **Step 2: 불일치 시 daily-ops.md 룰 서술 또는 campaign-analyst 프롬프트를 수정** (룰이 모호해서 판단이 흔들리는 지점을 문장으로 고정)
- [ ] **Step 3: Commit** — `test: 일일 판단 픽스처 3케이스 통과`

---

### Task 23: 트리거 평가 + 마무리

- [ ] **Step 1: 트리거 평가** — skill-creator의 평가 방식으로 SKILL.md description 테스트. 긍정 쿼리 예: "내 앱에 광고 한번 돌려보고 싶어", "오늘 캠페인 성과 봐줘", "CPI가 뭐야?", "리텐션 어떻게 재?", "유저가 어디서 이탈하는지 보고 싶어" / 부정 쿼리 예: "인스타 피드 카피 써줘"(marketing-gtm 영역), "매출 리포트 만들어줘". 오탐·미탐 있으면 description 조정.
- [ ] **Step 2: 스펙 대조 셀프 리뷰** — 스펙 각 절(트랙 2종, 하이브리드 입력, API 2종, 예산 계산기 3지점, 정책 가드, YAGNI)이 산출물 어디에 구현됐는지 파일:줄로 확인. 누락 시 보완.
- [ ] **Step 3: 최종 lint + Commit + 태그**

```bash
bash scripts/lint.sh && git add -A && git commit -m "chore: v0.1.0" && git tag v0.1.0
```

- [ ] **Step 4: 효주님께 보고** — GitHub 공개는 승인 후 별도 진행(스펙 8절).
