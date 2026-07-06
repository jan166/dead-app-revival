# 분석 대시보드 세팅 가이드

> 최종 검증: 2026-07 — 콘솔 화면이 다르면 메뉴 이름으로 검색하고, 에이전트는 웹 검색으로 최신 UI를 보완할 것.

`/growth-lab:console` 단계에서 `challenge.yaml`의 `checklist.analytics_dashboard_created` 항목을
채우는 가이드다. 광고 콘솔(전환·캠페인)이 "돈이 얼마 나가서 몇 명 설치됐나"를 본다면, 이
문서가 세팅하는 제품 분석 대시보드는 **"들어온 사람들이 어디서 새고, 다시 오는가"**를 본다.
둘은 다른 도구이고, 이 문서는 후자만 다룬다.

세팅하는 것은 리포트 두 개다.

1. **퍼널(Funnel) 리포트** — `설치/방문 → onboarding_step_N → {activation}_first` 각 단계 사이
   전환율을 본다. 어디서 가장 많이 이탈하는지 읽는 게 목적.
2. **리텐션(Retention) 리포트** — activation한 사용자가 며칠 뒤 다시 핵심 기능을 쓰는지 본다.

이 둘을 하나의 보드(Board/Dashboard)에 핀으로 모으면 그 시점에 `analytics_dashboard_created`를
`true`로 갱신한다(1-4절 / 2-4절).

**역할 분담 — 이 문서에서 중복 서술하지 않는 것:**
- 이벤트 이름·네이밍 규칙(`onboarding_step_N`, `_first` 접미사, activation 선택)은
  `activation-design.md`가 단일 소스다.
- 이벤트를 SDK에 심고 도착을 확인하는 코드/절차는 `sdk-recipes.md`(앱)·`web-sdk-recipes.md`(웹).
- 용어(퍼널·리텐션·CVR·activation 등) 정의는 `glossary.md`.
- 표본이 몇 건 이상이어야 비율을 믿어도 되는가(최소 표본 룰)는 `budget-math.md` 2절이 단일 소스다. 이 문서는
  그 수치를 **재서술하지 않고 참조만** 한다(3-3절).
- 광고 쪽 전환·캠페인 세팅은 콘솔 가이드 3종(`android-google-ads.md`·`ios-meta.md`·`web-google-ads.md`).
- 스키마 필드명·값은 `state-schema.md`.

> **⚠️ 이 문서의 작업은 돈이 나가지 않는다.** Mixpanel/Amplitude 무료 플랜에서 리포트를
> 만드는 것뿐이라 에이전트가 화면 경로를 안내하고 사용자가 클릭해 만든다. (돈이 나가는
> 광고 게시는 콘솔 가이드 쪽 규율을 따른다.)

`analytics`가 `mixpanel`이면 1절, `amplitude`면 2절로 간다. 읽는 법(3절)은 공통이다.

---

## 1. Mixpanel

프로젝트가 이미 이벤트를 받고 있다고 전제한다(안 받고 있으면 먼저 `sdk-recipes.md`/
`web-sdk-recipes.md`의 이벤트 도착 확인 절차부터). 이벤트가 최소 몇 번은 실제로 발생해야
드롭다운 목록에 이름이 뜬다.

### 1-1. 프로젝트 확인

1. [mixpanel.com](https://mixpanel.com) 로그인 → 오른쪽 위 프로젝트 선택 메뉴에서 이 앱의
   프로젝트가 맞는지 확인. (여러 프로젝트가 있으면 이벤트가 도착하는 그 프로젝트여야 한다.)
2. 왼쪽 위 **Reports**(또는 **+** 버튼) 메뉴가 리포트를 만드는 진입점이다.

### 1-2. Funnels 리포트 만들기

1. 왼쪽 메뉴 **Reports → Funnels** (또는 상단 **+ → Funnels**) 클릭 → 빈 퍼널 빌더가 열린다.
2. **+ Add** 를 눌러 단계를 **아래 순서대로** 추가한다. 각 단계마다 드롭다운에서 이벤트를
   하나씩 고른다.
   - **1단계:** `first_open` (모바일) — 웹 트랙이면 대신 `page_view`(랜딩 방문).
   - **2단계~:** `onboarding_step_1`, `onboarding_step_2`, … (실제로 정의한 온보딩 단계 수만큼).
   - **마지막 단계:** activation 이벤트 = `challenge.yaml`의 `activation.event`
     (예: `pushup_unlock_first`). `_first` 접미사가 붙은 그 이벤트다.
   - 단계 이름·개수의 근거는 `activation-design.md`. 여기서는 "그 이벤트들을 이 순서로 넣는다"까지만.
3. **전환 창(Conversion window)** — 단계 오른쪽/상단의 시간 설정. activation을 "설치 후 첫
   세션 내" 행동으로 잡았다면(그게 `activation-design.md`의 원칙) 창을 짧게(예: 1일) 두면
   "첫 진입에서 activation까지"가 더 또렷하게 보인다. 잘 모르겠으면 기본값으로 둔다.
4. **측정 기준:** 기본값인 **Unique conversion rate**(사용자당 1회 기준 전환율)를 쓴다 —
   activation의 "1인 1회" 원칙과 맞는다(`activation-design.md` 2절).
5. **날짜 범위:** 상단에서 챌린지 시작일 이후로 맞춘다(예: Last 7 days).
6. **저장:** 오른쪽 위 **Save**. 이름을 `Activation Funnel` 처럼 붙인다.

> 화면 개편으로 **Funnels**가 **Insights**나 통합 리포트 안의 한 유형으로 들어가 있을 수
> 있다. 그 경우 리포트 유형에서 "Funnel"을 고르면 같은 빌더다.

### 1-3. Retention 리포트 만들기

1. 왼쪽 메뉴 **Reports → Retention** (또는 상단 **+ → Retention**).
2. **기준 이벤트(첫 행동, "born"/"Did" event):** activation 이벤트(`activation.event`)를 고른다.
   - 즉 "activation한 그날"을 0일차로 잡는다. (설치일이 아니라 activation일 기준이라는 점이
     중요하다 — 우리가 궁금한 건 "가치를 경험한 사람이 다시 오는가"이다.)
3. **리턴 이벤트(다시 온 행동, "Returned"/"Then" event):** 핵심 사용 이벤트를 고른다 —
   activation 이벤트의 **반복 버전**(`_first` 없는 동명 이벤트, 예: `pushup_unlock`)이 있으면
   그것이 가장 자연스럽다. 없으면 앱을 다시 열었다는 신호(`app_open`/세션 시작, 웹은 재방문
   `page_view`)로 대신한다.
   - 반복 이벤트를 따로 둘지 여부는 `activation-design.md`의 네이밍 절 참조.
4. **리텐션 유형:** 초기 관찰엔 **Unbounded**(그날 이후 아무 때나 리턴) 또는 기본값으로
   둔다. 주 단위로 보고 싶으면 단위를 Week로 바꾼다.
5. **저장:** **Save**, 이름 `Activation Retention`.

### 1-4. 보드에 핀 (checklist 갱신 지점)

두 리포트를 한 화면에 모은다.

1. 저장한 Funnel 리포트 화면에서 **Save**(또는 **Add to Board / Pin to Board**) → **새 보드
   만들기**를 선택하고 `growth-lab` 처럼 이름을 붙인다.
2. Retention 리포트도 열어 같은 보드에 추가(**Add to Board → 방금 만든 보드**).
3. 보드에 퍼널·리텐션 두 카드가 함께 보이면 완료.

→ 이 시점에 `challenge.yaml`의 `checklist.analytics_dashboard_created: true`로 갱신한다.
(이 항목까지 포함해 `checklist`가 전부 `true`가 되면 phase가 `live`로 넘어간다 —
`state-schema.md` 2절.)

---

## 2. Amplitude

Mixpanel과 구성은 같다(퍼널 + 리텐션 → 대시보드). 메뉴 경로만 다르다. 마찬가지로 이벤트가
실제로 도착하고 있어야 차트 빌더의 이벤트 목록에 뜬다.

### 2-1. 프로젝트 확인

1. [amplitude.com](https://amplitude.com) 로그인 → 왼쪽 아래/위 프로젝트(스페이스) 선택에서
   이 앱 프로젝트가 맞는지 확인.
2. 왼쪽 **Create**(또는 **+ New**) → **Chart** 가 차트를 만드는 진입점이다.

### 2-2. Funnel Analysis 차트

1. **+ New → Chart → Funnel Analysis** 선택.
2. **Events 모듈**에 단계를 **순서대로** 추가한다(1-2절과 동일한 이벤트·순서):
   - `first_open`(모바일) / `page_view`(웹) → `onboarding_step_1` → `onboarding_step_2` → … →
     activation 이벤트(`activation.event`).
3. **Segmentation 모듈:** 특정 사용자군만 보고 싶을 때 조건을 건다. 초기엔 비워 두고 전체를 본다.
4. **전환 창(conversion window):** 필요하면 조정(1-2절 3번과 같은 취지).
5. **날짜 범위:** 상단에서 챌린지 기간으로.
6. 오른쪽 위 **Save**, 이름 `Activation Funnel`.

### 2-3. Retention Analysis 차트

1. **+ New → Chart → Retention Analysis**.
2. **Starting event(시작 이벤트):** activation 이벤트(`activation.event`) — Mixpanel의 기준
   이벤트와 같은 뜻(activation한 날이 0일차).
3. **Returning event(리턴 이벤트):** 핵심 사용 이벤트(반복 버전 이벤트 또는 세션/재방문 신호).
   2-2절과 같은 판단.
4. **리텐션 유형:** 초기엔 기본(Unbounded/N-day 중 기본값), 주간으로 보려면 Weekly.
5. **Save**, 이름 `Activation Retention`.

### 2-4. Dashboard에 추가 (checklist 갱신 지점)

1. 저장한 Funnel 차트에서 **Add to Dashboard**(없으면 대시보드를 먼저 **+ New → Dashboard**로
   만든 뒤 차트를 추가) → 새 대시보드 이름 `growth-lab`.
2. Retention 차트도 같은 대시보드에 추가.
3. 두 차트가 한 대시보드에 보이면 완료.

→ `challenge.yaml`의 `checklist.analytics_dashboard_created: true`로 갱신(1-4절과 동일한 의미).

> Amplitude는 **Product Analytics**로 Onboarding·Retention 등 기본 차트 묶음을 자동 제공하기도
> 한다. 이걸 출발점으로 삼아도 되지만, 우리 activation 이벤트를 시작 이벤트로 지정한
> 커스텀 차트가 결국 필요하다 — 자동 묶음은 참고용, 위 두 차트가 이 챌린지의 본체다.

---

## 3. 공통 — 읽는 법

리포트를 만드는 것보다 **읽는 게** 이 문서의 진짜 목적이다. `/daily`·`/review`에서 이 화면을
아래처럼 해석한다.

### 3-1. 이탈 지점 읽는 법 (퍼널)

퍼널은 단계별로 "이만큼 들어와서 이만큼 넘어갔다"를 보여준다. 볼 것은 **단계 사이 전환율**,
그중에서도 **가장 크게 떨어지는 한 칸**이다.

예를 들어 이런 표가 나왔다고 하자:

| 단계 | 도달 인원 | 직전 단계 대비 전환율 |
|---|---|---|
| `first_open` | 100 | — |
| `onboarding_step_1` | 82 | 82% |
| `onboarding_step_2` | 40 | **49%** ← 가장 크게 샘 |
| `{activation}_first` | 30 | 75% |

- **읽는 법:** 절대 인원이 아니라 **칸과 칸 사이 %**를 본다. 위 예에서 가장 많이 새는 곳은
  `onboarding_step_1 → onboarding_step_2`(49%)다. "설치는 되는데 온보딩 2단계에서 절반이
  나간다" = 이번 사이클에서 가장 먼저 고칠 화면이 그 단계라는 뜻.
- 마지막 칸(→ activation)이 낮으면 "온보딩은 끝까지 오는데 정작 핵심 가치 경험 직전에
  이탈" — activation을 여는 UX(버튼·설명·권한 요청 등)를 의심한다.
- 이 "가장 많이 새는 칸"이 `/review` 리포트의 **제품 개선 백로그** 1순위가 된다
  (`state-schema.md`의 report.md 골격).

### 3-2. 반복 사용 지표 읽는 법 (리텐션)

리텐션 리포트는 activation한 사람들이 며칠 뒤 몇 %나 다시 왔는지를 보여준다.

- **리텐션 커브:** 보통 0일차 100%에서 시작해 뚝 떨어졌다가 완만해진다. 봐야 할 것은
  **떨어진 뒤 바닥이 0으로 수렴하는가, 아니면 어느 수준에서 평평해지는가**다. 평평해지는
  구간(예: D3 이후 20%에서 유지)이 있으면 "그만큼은 진짜 남는 사용자"라는 신호 — 제품이
  붙잡는 힘이 있다는 초기 증거다. 계속 0으로 흘러내리면 activation은 됐지만 재방문 이유가
  약하다는 뜻.
- **주간 리턴(Weekly):** 7일 챌린지에서는 일 단위 표본이 얇으니, 일별이 들쭉날쭉하면 주
   단위로 바꿔 "첫 주에 다시 온 비율" 하나만이라도 방향으로 읽는다.
- activation일을 0일차로 잡았으므로, 이 커브는 "설치가 아니라 **가치를 경험한** 사람의
  잔존"이다 — 설치 기준 리텐션보다 제품의 진짜 훅을 더 정확히 보여준다.

### 3-3. 세그먼트로 쪼갤 때 — 표본 경고

퍼널·리텐션을 **국가별/채널별로 분해(breakdown/segment)** 하면 "인도 사용자는 activation
잘 하는데 미국은 이탈이 크다" 같은 게 보이고 싶어진다. 하지만 이 저예산 챌린지에서 세그먼트로
쪼개면 각 칸의 표본이 급격히 작아진다.

- **규칙:** 한 세그먼트의 해당 단계 표본이 **`budget-math.md` 2절의 최소 표본 룰에 못 미치면
  그 비율은 노이즈**다. 성급히 "이 나라가 낫다"고 결론 내지 않는다. (구체적 건수 기준은
  재서술하지 않는다 — `budget-math.md`가 단일 소스이니 그 절을 그대로 따른다.)
- 전체(세그먼트 안 나눈) 퍼널·리텐션은 표본이 합쳐져 더 믿을 만하다. **먼저 전체로 이탈
  지점을 잡고**, 세그먼트 분해는 "표본이 충분한 큰 세그먼트에 한해, 방향 힌트로만" 쓴다.
- 무엇이 이번 예산으로 검증 가능/불가능인지의 판단도 `budget-math.md`(`/start`의 검증 가능·
  불가능 목록)를 따른다.

---

## 참고 (2026-07 검증 시 확인한 최신 UI)

- **Mixpanel:** 리포트는 왼쪽 **Reports** 또는 상단 **+**에서 **Funnels / Retention** 유형으로
  생성. Funnels는 **+ Add**로 단계(이벤트) 추가, 기본 측정은 **Unique conversion rate**.
  Retention은 born/return(기준/리턴) 이벤트 두 개 지정. 저장 시 **Save → 보드 생성/추가(Add to
  Board)**로 한 보드에 모음. 개편으로 Funnels가 Insights 등 통합 리포트의 한 유형으로 들어가
  있을 수 있음 — 그 경우 리포트 유형에서 선택.
- **Amplitude:** **+ New → Chart → Funnel Analysis / Retention Analysis**. Funnel은 Events 모듈에
  단계 추가 + Segmentation 모듈, Retention은 Starting/Returning 이벤트 지정. 저장 후 **Add to
  Dashboard**(또는 **+ New → Dashboard** 먼저 생성)로 한 대시보드에 모음. Onboarding·Retention
  기본 차트를 묶은 **Product Analytics**가 별도 제공되나, 우리 activation 이벤트 기준 커스텀
  차트가 본체.
- 메뉴 명칭이 다르면 "Funnel"/"Retention"으로 검색하거나 최신 UI를 웹 검색으로 보완할 것.
