# iOS / Meta 광고 콘솔 세팅 가이드

> 최종 검증: 2026-07 — 콘솔 화면이 다르면 메뉴 이름으로 검색하고, 에이전트는 웹 검색으로 최신 UI를 보완할 것.

`track: app` + `platform: ios`인 사용자가 `/growth-lab:console` 단계에서 따라 하는
콘솔 세팅 가이드다. iOS는 Google Ads 대신 **Meta(Facebook) 광고 + Facebook SDK App
Events** 경로를 쓴다. `challenge.yaml`의 `checklist` 세 항목을 순서대로 채우고, D4 입찰
전환까지 다룬다:

```yaml
checklist:
  fb_sdk_verified: false       # 2절 — Facebook SDK App Events 수신 확인
  app_events_visible: false    # 2절 — 이벤트 관리자에서 activation 이벤트 확인
  campaign_created: false      # 4절 — Meta 앱 홍보 캠페인 생성·게시
```

(`analytics_dashboard_created`는 `analytics-dashboards.md`가 담당하므로 이 문서 범위 밖이다.)

**역할 분담 — 이 문서에서 중복 서술하지 않는 것:**
- 용어(CPI·ATT·SKAdNetwork·AEM·전환 창 등) 정의는 `glossary.md`.
- Facebook SDK 설치·초기화·이벤트 로깅 코드는 `sdk-recipes.md`.
- 광고 소재 카피(1차 텍스트·헤드라인 문구)는 `ad-creatives.md`.
- "언제 D4 전환할지"의 **판단 룰**은 `daily-ops.md`, 그 근거 수치는 `budget-math.md`.
- activation 이벤트 선택과 "1인 1회" 집계 원칙은 `activation-design.md`.
- 스키마 필드명·값은 `state-schema.md`가 단일 소스다.

> **⚠️ 돈이 나가는 단계는 반드시 사용자가 직접 클릭한다.** 광고 계정 결제 수단 등록(1절)과
> 캠페인 게시(4절)는 에이전트가 대신 눌러서는 안 된다. 에이전트는 화면·경로를 안내만 하고,
> 실제 버튼은 사용자가 확인 후 직접 누른다.

---

## 1. 사전 준비

시작 전에 아래가 준비돼 있어야 한다.

1. **Meta 비즈니스 포트폴리오 + 광고 계정 + 결제 수단** —
   [business.facebook.com](https://business.facebook.com)에서 비즈니스 포트폴리오
   (구 비즈니스 관리자)를 만들고 그 안에 **광고 계정**을 생성한다. 광고 계정
   **결제 설정(Payment settings)**에 카드 등 결제 수단을 등록한다. **이 단계는 사용자가
   직접** 한다 — 결제 수단 등록은 에이전트가 대행하지 않는다. 통화(currency)는 한 번
   정하면 못 바꾸니 원화(KRW)로 두면 일 예산을 1만원 단위로 그대로 입력할 수 있어 편하다.
2. **Meta 개발자 앱 생성 → iOS 플랫폼 추가 → 번들 ID 등록** —
   [developers.facebook.com](https://developers.facebook.com) → **내 앱(My Apps) → 앱 만들기**로
   앱을 만든다. 앱 유형은 안내에 따라 선택한다. 만든 앱의 **설정(Settings) → 기본 설정(Basic)**
   맨 아래 **플랫폼 추가(+ Add Platform) → iOS**를 눌러 iOS 플랫폼을 추가하고, **번들 ID
   (Bundle ID)**를 Xcode 프로젝트와 똑같이 입력한다.
   - 여기서 발급되는 **앱 ID(App ID)**와 **클라이언트 토큰(Client Token)**을 SDK 초기화에
     쓴다. 이 값을 앱에 넣고 SDK를 붙이는 **코드 작업 자체는 `sdk-recipes.md`가 담당**한다 —
     여기서는 "SDK가 초기화돼 있고 이벤트를 Meta로 보내고 있는 상태"를 전제로 한다.
3. **App Store 출시 앱 URL 연결** — 앱이 App Store에 올라가 있어야 앱 홍보 캠페인을 만들 수
   있다. 개발자 앱 설정에 **App Store 앱 URL(또는 App Store ID)**을 연결한다. 아직 심사 중이면
   출시가 끝난 뒤 이 절부터 이어서 진행한다.

---

## 2. 앱 이벤트 확인 (`fb_sdk_verified`, `app_events_visible`)

목표는 두 가지다. (1) SDK가 Meta로 이벤트를 **보내고 있는지** 확인(`fb_sdk_verified`),
(2) 그중 **activation 이벤트**(`challenge.yaml`의 `activation.event`)가 이벤트 관리자에
**보이는지** 확인(`app_events_visible`). SDK 연결이 안 돼 있으면 뒤 단계가 전부 무의미하므로
캠페인 생성보다 먼저 여기서 막는다.

### 2-1. SDK 수신 확인 — 테스트 이벤트 도구 (`fb_sdk_verified`)

1. [business.facebook.com/events_manager](https://business.facebook.com/events_manager) →
   **데이터 소스(Data sources)**에서 1절에서 만든 **앱**을 선택.
2. 상단 **테스트 이벤트(Test events)** 탭으로 이동.
3. 안내대로 **개발 빌드의 앱을 실기기에서 실행**하고 activation에 해당하는 화면까지
   조작한다 — 앱에서 이벤트가 발생하면 이 화면 표에 실시간으로 뜬다.
   - 이벤트가 표에 나타나면 SDK 연결 성공 → `checklist.fb_sdk_verified: true`.
   - **이벤트가 관리자에 반영되기까지 최대 30분** 걸릴 수 있으니, 테스트 이벤트 탭에서 즉시
     안 보인다고 바로 SDK 문제로 단정하지 않는다.
   - 실기기에서 코드 없이 이벤트를 흘려보내는 디버그 로깅 설정(`FacebookCodelessDebugLogEnabled`
     등)은 **SDK 쪽 설정이므로 `sdk-recipes.md`가 담당**한다 — 여기서는 "테스트 이벤트 탭에서
     확인한다"는 절차만.

### 2-2. activation 이벤트가 보이는지 (`app_events_visible`)

1. 이벤트 관리자 → 같은 앱 → **개요(Overview)** 또는 **이벤트(Events)** 목록.
2. 기본 이벤트(설치·앱 실행 등)와 함께, **activation 커스텀 이벤트**(`activation.event` 값,
   예: `workout_unlock_first`)가 목록에 잡히는지 확인한다.
   - 커스텀 이벤트는 앱에서 **최소 1번은 발생해야** 목록에 나타난다. 안 보이면 2-1의 테스트
     이벤트 도구로 그 이벤트가 실제 도착하는지 먼저 확인하고, 도착조차 안 하면 광고 문제가
     아니라 로깅 문제다 → `sdk-recipes.md`.
   - activation 이벤트를 **어떤 이름·기준으로 하나 잡을지, "1인 1회"로 셀지**는
     `activation-design.md`가 정한다. 여기서는 "그 이벤트가 관리자에 보이는가"만 확인한다.

**확인:** activation 이벤트가 이벤트 관리자 목록에 보이면 → `checklist.app_events_visible: true`.

---

## 3. ATT / SKAdNetwork — iOS 측정이 흐릿한 이유

iOS는 Android보다 **광고 측정이 근본적으로 흐릿하다.** 초보 입장에서 "왜 숫자가 안 맞지?"로
헤매기 쉬우니 원리를 먼저 알아 둔다.

- **ATT(앱 추적 투명성):** iOS는 앱이 광고 추적을 하려면 사용자에게 "추적을 허용할까요?"를
  물어야 한다(ATT 팝업). 사용자가 **거부**하면 그 사용자는 광고 클릭과 앱 설치를 개별적으로
  이어 붙이는 **어트리뷰션이 제한**된다. 상당수가 거부하므로, Meta가 "이 설치는 이 광고 덕분"
  이라고 정확히 집계할 수 있는 비율이 애초에 낮다.
- **SKAdNetwork / AEM(집계 이벤트 측정):** 그래서 iOS는 개별 추적 대신 Apple의
  **SKAdNetwork**와 Meta의 **AEM**으로 **집계·익명화된** 형태로 성과를 받는다. 이 방식은
  개인 단위가 아니라 캠페인 단위 합계로만 오고, **집계 지연(수 시간~수일)**과 **일부 유실**이
  있다. 즉 "오늘 발생한 activation"이 오늘 광고 대시보드에 다 안 뜨는 게 정상이다.

### activation 이벤트를 측정 스키마에 넣기

iOS 성과 측정에 activation을 반영하려면, 그 이벤트가 이벤트 관리자의 **집계 측정 대상에
들어가 있어야** 한다.

1. 이벤트 관리자 → 해당 앱 → **설정(Settings)** 안의 **집계 이벤트 측정(Aggregated Event
   Measurement) / SKAdNetwork 구성** 항목으로 이동.
2. 앱 이벤트 목록에서 **activation 이벤트가 측정 대상에 포함**돼 있는지 확인한다(2절에서
   이벤트가 보이는 상태라면 대개 자동으로 잡힌다).

> **최신 동작(2025 년 중 변경):** 예전에는 iOS 전환 값 스키마에 이벤트를 **최대 8개까지
> 수동으로 우선순위 지정**해야 했는데, Meta가 이 수동 우선순위와 8개 제한을 없애고 **AEM이
> 자동으로 집계**하도록 바꿨다. 그래서 지금은 대개 **직접 우선순위를 줄 것이 없고**, "activation
> 이벤트가 앱 이벤트로 잡혀 있는지"만 확인하면 된다. 콘솔 화면에 아직 수동 우선순위 UI가
> 남아 있으면 activation 이벤트를 상위에 두되, 없다면 정상이다.

### ⭐ 실용 조언: 저예산 챌린지에선 Mixpanel 숫자를 믿어라

위 제약 때문에 iOS 광고 콘솔의 activation 수치는 **집계 지연·유실·모델링**이 섞여 있어,
일 1만원·7일 같은 소규모에선 특히 요동친다. **제품이 실제로 activation을 일으켰는지**를
판단하는 지표로는 앱 안에서 직접 찍는 **Mixpanel(또는 Amplitude) 쪽 숫자가 더 신뢰할 만하다**
— 이건 광고 어트리뷰션과 무관하게 "그 행동이 실제로 일어났는가"를 그대로 세기 때문이다.
광고 콘솔 숫자는 "입찰 최적화를 위한 신호"로, Mixpanel 숫자는 "제품 판단 지표"로 나눠 본다.
`/daily` 분석도 이 구분을 전제로 한다(자세한 판단은 `daily-ops.md`).

---

## 4. 캠페인 생성 (`campaign_created`)

Meta는 앱 홍보 캠페인을 **Advantage+ 앱 캠페인**으로 기본 생성한다(AI가 게재 위치·타깃·소재
조합을 자동으로 넓힌다). 여기서는 생성 클릭 순서만 다룬다.

1. [광고 관리자(Ads Manager)](https://business.facebook.com/adsmanager) → **+ 만들기(Create)**.
2. **캠페인 목표(Objective): 앱 홍보(App promotion)** 선택.
3. **Advantage+ 앱 캠페인** 여부: 기본으로 켜져 있으면 그대로 둔다(저예산 1인 운영에선 자동화에
   맡기는 편이 유리하다). 수동 세부 설정이 꼭 필요할 때만 끈다.
4. **앱 선택:** 플랫폼 **iOS** 선택 → 1절에서 연결한 **본인 앱** 선택.
5. **지역·언어(광고 세트 설정):**
   - **지역(Locations): 전 세계(Worldwide)** — 저예산에서 특정 국가만 좁히면 CPI가 높은
     지역에 갇힐 수 있어, 초기엔 넓게 열고 데이터로 좁힌다.
   - **언어(Languages): 영어(English)** — 소재를 영어로 준비하는 기본 트랙 기준.
     (지역·언어 전략을 바꿀 근거는 `budget-math.md`의 지역별 CPI 표 참조.)
6. **예산(Budget): 일 10,000원** 입력(`challenge.yaml`의 `budget.daily_krw`).
7. **최적화 이벤트(Optimization event): 앱 설치(App installs)** 선택.
   - 이것이 스키마의 `campaign.bid_strategy: install_volume`에 대응한다.

   > **왜 처음부터 인앱 액션(activation) 최적화를 안 쓰나 (D1~D3 워밍업):**
   > 입찰 시스템이 "activation할 사람"을 찾으려면 광고 세트에 activation 이벤트가 충분히
   > 쌓여야 학습을 마친다(Meta 기준 대략 **7일에 50건**). 그런데 일 1만원 예산에선 첫날부터
   > 그만큼의 activation이 나오지 않는다. 처음부터 인앱 액션 최적화를 걸면 데이터가 없어 배달이
   > 거의 멈추거나 CPI가 급등한다. 그래서 D1~D3는 **앱 설치**로 돌려 설치·activation 데이터를
   > 먼저 모으고(워밍업), 신호가 충분해지는 D4에 인앱 액션 최적화로 갈아탄다(5절). iOS는
   > 집계 지연까지 겹쳐 학습이 더 느리므로 이 워밍업이 특히 중요하다. 전환 시점 판단은
   > `daily-ops.md`.
8. **소재(Ads):** 1차 텍스트·이미지·영상 슬롯을 채운다.
   - **각 카피(1차 텍스트/헤드라인) 문구 자체는 `ad-creatives.md`가 담당**한다 — 여기서는
     슬롯을 채운다는 것만. 짧은 세로 영상·이미지 여러 개를 넣을수록 Meta가 조합을 넓게
     실험한다.
9. **게시(Publish):** 검토 후 **게시 버튼은 사용자가 직접 클릭**한다 — 게시 순간부터 과금이
   시작되므로 에이전트가 대신 누르지 않는다.

**확인:** 캠페인이 "게재 중/검토 중" 상태로 목록에 뜨면 완료.
→ `checklist.campaign_created: true`로 갱신. 이 항목까지 `true`가 되면 phase가 `live`로
넘어간다(전이 규칙은 `state-schema.md` 2절).

---

## 5. D4 입찰 전환 (install_volume → in_app_action)

D1~D3 워밍업으로 activation 데이터가 충분히 쌓였다고 `daily-ops.md`의 룰이 판단하면, 광고
세트의 **최적화 이벤트**를 activation으로 바꾼다. **새 캠페인을 만들지 않고 기존 광고 세트의
최적화만 바꾼다**(학습·설치 데이터를 유지하려고).

1. 광고 관리자 → 해당 앱 홍보 캠페인 → **광고 세트(Ad set)** 선택 → **수정(Edit)**.
2. **최적화 이벤트(Optimization event / What you want to optimize for)**를
   **앱 이벤트(App events)** 로 변경.
3. **대상 이벤트(target event):** 2절에서 확인한 **activation 이벤트**를 선택.
4. 저장.

이 변경은 스키마의 **`campaign.bid_strategy` 값을 `install_volume` → `in_app_action`으로**
갱신하는 것과 1:1 대응한다. 콘솔에서 최적화를 바꿨으면 `challenge.yaml`의 이 필드도 함께
바꾼다.

> 전환 직후 하루 이틀은 배달량이 줄거나 CPA가 출렁일 수 있다(재학습 기간). iOS는 집계 지연이
> 겹쳐 더 크게 흔들릴 수 있다 — 정상이며, 하루치로 성급히 되돌리지 않는다. 판단은 `daily-ops.md`.

---

## 6. 트러블슈팅

### 6-1. 이벤트가 안 잡힐 때 — 이 순서로 확인

이벤트 수가 0으로 멈춰 있으면 **아래·바깥 순서**(앱 → SDK → 지연)로 하나씩 좁힌다.

1. **테스트 이벤트 도구로 이벤트부터 확인**(2-1절) — 앱에서 activation 이벤트가 실제로 발생해
   Meta에 도착하는가? 안 온다면 광고 문제가 아니라 SDK/로깅 문제다 → `sdk-recipes.md`의
   초기화·로깅 절차로 먼저 해결.
2. **SDK 초기화 확인** — 앱 ID·클라이언트 토큰이 맞게 들어갔는지, SDK가 앱 시작 시 초기화되는지
   (`sdk-recipes.md`). 초기화가 안 되면 이벤트 자체가 안 나간다.
3. **어트리뷰션 창·집계 지연** — 위가 다 정상인데 숫자가 늦다면 iOS 특성이다. SKAdNetwork/AEM
   집계는 **수 시간~수일** 지연되고 일부는 유실된다(3절). 오늘 activation이 콘솔에 다 안 보이는
   게 정상 — `/daily` 분석은 이 지연을 감안하고, 제품 판단은 Mixpanel 숫자를 우선한다.

### 6-2. 광고 심사 지연

새 캠페인은 게시 후 **심사(검토)**를 거친다. 보통 하루 이내지만 더 걸릴 수 있다. "검토 중"
상태 동안엔 노출이 없거나 적으니, 게시 첫날 노출이 0이라고 소재를 성급히 갈아엎지 않는다.

### 6-3. 신규 광고 계정 지출 한도 (사전 고지)

새로 만든 Meta 광고 계정은 신뢰도가 쌓이기 전까지 **일일 지출 한도(spending limit)**가 낮게
걸려 있을 수 있다(계정 신규 제한). 일 1만원 챌린지는 대개 이 한도 안에 들어오지만, 예산이
설정값만큼 다 안 나가면 결제 수단 확인 상태와 함께 **계정 지출 한도**를 점검한다. 한도는 계정을
정상 운영하면 자동으로 올라간다.

---

## 참고 (2026-07 검증 시 확인한 최신 UI·정책)

- 앱 홍보 캠페인은 **Advantage+ 앱 캠페인**으로 기본 생성(자동화 기본 ON). 캠페인 목표
  **앱 홍보** → 앱 선택 → 최적화 이벤트 **앱 설치(Install volume)**, D4 전환 시
  **앱 이벤트(App events / In-app actions)**.
- 이벤트 확인은 이벤트 관리자 → 데이터 소스(앱) → **테스트 이벤트** 탭. 이벤트 반영까지
  **최대 30분**.
- 학습 종료 기준은 광고 세트당 대략 **7일 50건**. iOS는 집계 지연으로 더 느리므로 D1~D3
  설치 워밍업 후 D4 전환 권장.
- **AEM 정책 변경(2025 년 중):** 예전 iOS 전환 값 스키마의 **8개 이벤트·수동 우선순위**가
  없어지고 AEM 자동 집계로 바뀌었다. 콘솔에 수동 우선순위 UI가 없으면 정상 — activation
  이벤트가 앱 이벤트로 잡혀 있는지만 확인한다.
- 콘솔 개편으로 메뉴 위치가 다르면 메뉴 이름으로 검색하거나 최신 UI를 웹 검색으로 보완할 것.
