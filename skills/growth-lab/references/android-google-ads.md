# Android / Google Ads 콘솔 세팅 가이드

> 최종 검증: 2026-07 — 콘솔 화면이 다르면 메뉴 이름으로 검색하고, 에이전트는 웹 검색으로 최신 UI를 보완할 것.

`track: app` + `platform: android`인 사용자가 `/growth-lab:console` 단계에서 따라 하는
콘솔 세팅 가이드다. `challenge.yaml`의 `checklist` 세 항목을 순서대로 채우고, D4 입찰 전환
방법까지 다룬다:

```yaml
checklist:
  firebase_linked: false       # 2절 — Firebase ↔ Google Ads 연결
  conversion_imported: false   # 3절 — activation 이벤트를 전환으로 가져오기
  campaign_created: false      # 4절 — App campaign(UAC) 생성·게시
```

(`analytics_dashboard_created`는 `analytics-dashboards.md`가 담당하므로 이 문서 범위 밖이다.)

**역할 분담 — 이 문서에서 중복 서술하지 않는 것:**
- 용어(CPI·tCPA·UAC·전환 창 등) 정의는 `glossary.md`.
- SDK 설치·이벤트 로깅 코드는 `sdk-recipes.md`.
- 광고 소재 카피(헤드라인·설명 문구)는 `ad-creatives.md`.
- "언제 D4 전환할지·tCPA를 얼마로 잡을지"의 **판단 룰**은 `daily-ops.md`, 그 근거 수치는 `budget-math.md`.
- activation 이벤트 선택과 "1인 1회" 집계 원칙은 `activation-design.md`.
- 스키마 필드명·값은 `state-schema.md`가 단일 소스다.

> **⚠️ 돈이 나가는 단계는 반드시 사용자가 직접 클릭한다.** 결제 프로필 등록과 캠페인
> 게시(4-8절)는 에이전트가 대신 눌러서는 안 된다. 에이전트는 화면·경로를 안내만 하고,
> 실제 버튼은 사용자가 확인 후 직접 누른다.

---

## 1. 사전 준비

시작 전에 아래 3가지가 준비돼 있어야 한다.

1. **Google Ads 계정 + 결제 프로필** — [ads.google.com](https://ads.google.com) 로그인 후
   결제 프로필(카드·주소·통화)을 등록한다. **이 단계는 사용자가 직접** 한다 — 결제 수단
   등록은 에이전트가 대행하지 않는다. 통화는 원화(KRW)로 설정하면 일 예산을 1만원 단위로
   그대로 입력할 수 있어 편하다.
   - 처음 계정을 만들면 "스마트 모드"로 시작될 수 있다. 좌측 하단 **설정(톱니) → 전문가 모드로
     전환**을 눌러 전문가 모드에서 진행한다(App campaign 세부 설정은 전문가 모드에서 가능).
2. **Firebase 프로젝트 + Android 앱 등록** — [console.firebase.google.com](https://console.firebase.google.com)
   에서 프로젝트를 만들고, 프로젝트 안에 **Android 앱**을 등록한다(패키지 이름 입력).
   등록 과정에서 받은 **`google-services.json`** 파일이 앱 모듈(`android/app/`)에 들어가 있어야
   한다. 이 파일을 넣고 SDK를 붙이는 **코드 작업 자체는 `sdk-recipes.md`가 담당**한다 —
   여기서는 "파일이 있고 앱이 Firebase에 데이터를 보내고 있는 상태"를 전제로 한다.
3. **Google Ads 계정과 Firebase 프로젝트가 같은 Google 계정 소유** — 연결하려면 그 Google
   계정이 Firebase 프로젝트의 **소유자(Owner)**여야 하고, Google Ads 계정에도 접근 권한이
   있어야 한다. 두 콘솔을 같은 계정으로 로그인해 두면 이후 연결이 매끄럽다.

---

## 2. Firebase ↔ Google Ads 연결 (`firebase_linked`)

Firebase에서 연결을 시작하는 쪽이 가장 단순하다.

1. Firebase 콘솔 → 왼쪽 위 **프로젝트 개요(Project Overview)** 옆 **⚙️ → 프로젝트 설정
   (Project settings)**.
2. 상단 탭에서 **통합(Integrations)** 탭으로 이동.
3. 목록에서 **Google Ads** 카드를 찾아 **연결(Link)** 클릭.
4. 안내에 따라 연결할 **Google Ads 계정을 선택**하고 **연결/계속(Link and continue)**.
   - 자동 태그 지정·데이터 공유 동의 화면이 나오면 그대로 진행한다.

**확인:** 연결이 끝나면 통합 탭의 Google Ads 카드가 "연결됨(Linked)" 상태로 바뀐다.
→ `challenge.yaml`의 `checklist.firebase_linked: true`로 갱신.

> 콘솔 개편으로 메뉴 위치가 다르면 프로젝트 설정 안에서 **"Google Ads"** 로 검색하거나,
> 반대 방향(Google Ads → 도구 및 설정 → 연결된 계정 → Google Analytics(Firebase))에서도
> 같은 연결을 만들 수 있다.

---

## 3. 전환 이벤트 가져오기 (`conversion_imported`)

목표는 **activation 이벤트**(`challenge.yaml`의 `activation.event`, 예: `pushup_unlock_first`)를
Google Ads의 **전환 액션**으로 등록해, 캠페인이 이 행동을 최적화 목표로 쓸 수 있게 하는 것이다.

### 3-1. Firebase에서 이벤트를 "전환(키 이벤트)"으로 표시

Firebase가 이벤트를 전환으로 표시해 두지 않으면 Google Ads가 가져올 수 없다.

1. Firebase 콘솔 → 왼쪽 메뉴 **Analytics → 이벤트(Events)**.
2. activation 이벤트(`activation.event` 값)를 목록에서 찾아, 오른쪽 **전환으로 표시(Mark as
   conversion)** 토글을 켠다.
   - 콘솔이 GA4 용어로 개편된 경우 "전환"이 **"키 이벤트(Key event)"** 로 표기될 수 있다 —
     같은 토글이다.
   - 이벤트가 목록에 아직 안 보이면 앱에서 그 이벤트가 최소 1번은 발생해야 나타난다.
     `sdk-recipes.md`의 DebugView 확인 절차로 이벤트가 실제로 도착하는지 먼저 확인한다.
   - 앱당 전환 이벤트는 **최대 10개**까지만 지정할 수 있으니 activation 이벤트 위주로 아껴 쓴다.

### 3-2. Google Ads에서 가져오기

1. Google Ads → 왼쪽 메뉴 **목표(Goals) → 전환(Conversions) → 요약(Summary)**.
2. **+ 새 전환 액션(+ New conversion action)** 클릭.
3. 전환 소스로 **앱(App)** 선택 → **Google 애널리틱스 4 속성 및 Firebase(Firebase)** 경로 선택.
4. 2절에서 연결한 프로젝트의 이벤트 목록에서 **activation 이벤트에 체크** → **가져오기/생성
   (Import/Create)**.
   - `첫 실행(first_open)`·인앱 구매 등은 기본 전환으로 이미 잡혀 있을 수 있다. 여기서
     추가로 챙기는 건 **activation 이벤트**다.

### 3-3. ⭐ 집계 방식을 "1회(One)"로

가져온 전환 액션을 열고 **집계(Count) 설정을 "1회(One / one per user)"** 로 맞춘다
("모든 전환(Every)"이 아니라).

- 이유: activation은 "**처음** 핵심 가치를 경험한 순간"이라 한 사용자당 한 번만 세야
  activation_rate·CPA 계산이 왜곡되지 않는다. 이는 `activation-design.md`의 **1인 1회 원칙**과
  연결되는, 클라이언트 로직과 별개로 광고 플랫폼 쪽에 두는 두 번째 안전장치다.

**확인:** 전환 요약 화면에 activation 전환 액션이 "집계: 1회"로 보이면 완료.
→ `checklist.conversion_imported: true`로 갱신.

---

## 4. App campaign(UAC) 생성 (`campaign_created`)

App campaign(UAC)이 무엇인지는 `glossary.md` 참조. 여기서는 생성 클릭 순서만 다룬다.

1. Google Ads → 왼쪽 메뉴 **캠페인(Campaigns)** → **+ 새 캠페인(+ New campaign)**.
2. **목표(objective):** **앱 프로모션(App promotion)** 선택.
3. **캠페인 하위 유형:** **앱 설치(App installs)** 선택.
4. **앱 선택:** 플랫폼 **Android** 선택 → 앱 이름/패키지로 검색해 **본인 앱 선택**.
5. **캠페인 이름** 입력 → **계속(Continue)**.
6. **위치·언어(Campaign settings):**
   - **위치(Location): 전 세계(All countries and territories)** — 저예산에서 특정 국가만
     좁히면 CPI가 높은 지역에 갇힐 수 있어, 초기엔 넓게 열고 데이터로 좁힌다.
   - **언어(Languages): 영어(English)** — 소재를 영어로 준비하는 기본 트랙 기준.
     (지역·언어 전략을 바꿀 근거는 `budget-math.md`의 지역별 CPI 표 참조.)
7. **예산·입찰(Budget and bidding):**
   - **예산(Budget): 일 10,000원** 입력(`challenge.yaml`의 `budget.daily_krw`).
     실제 하루 소진이 이 값과 정확히 같지 않을 수 있는 이유는 6-3절 참조.
   - **입찰 초점(What do you want to focus on?): 설치 수(Install volume)** 선택.
     이것이 스키마의 `campaign.bid_strategy: install_volume`에 대응한다.
   - **추적할 전환:** 3절에서 만든 **설치(download) 전환 액션**을 선택.
   - **목표 CPI(tCPI)는 비워 둔다** — 초반엔 값을 지정하지 않고 "설치 수 최대화"로 양을 확보한다.

   > **왜 처음부터 인앱 액션(activation) 최적화를 안 쓰나 (D1~D3 워밍업):**
   > 입찰 시스템이 "activation할 사람"을 찾으려면 activation 전환이 하루 수십 건씩 쌓여야
   > 학습이 된다. 그런데 일 1만원 예산에선 첫날부터 그만큼의 activation이 나오지 않는다.
   > 처음부터 인앱 액션 최적화를 걸면 데이터가 없어 배달이 거의 멈추거나 CPI가 급등한다.
   > 그래서 D1~D3는 **설치 수**로 돌려 설치·activation 데이터를 먼저 모으고(워밍업), 신호가
   > 충분해지는 D4에 인앱 액션 최적화로 갈아탄다(5절). 전환 시점 판단은 `daily-ops.md`.
8. **소재(Ad assets):** 헤드라인·설명·이미지·영상 슬롯을 채운다.
   - **각 카피(헤드라인/설명) 문구 자체는 `ad-creatives.md`가 담당**한다 — 여기서는 슬롯을
     채운다는 것만. 헤드라인 여러 개, 설명 여러 개, 세로/가로 이미지, 짧은 영상을 넣을수록
     Google이 조합을 넓게 실험한다.
9. **게시(Publish):** 검토 후 **게시 버튼은 사용자가 직접 클릭**한다 — 게시 순간부터 과금이
   시작되므로 에이전트가 대신 누르지 않는다.

**확인:** 캠페인이 "운영 가능/검토 중" 상태로 목록에 뜨면 완료.
→ `checklist.campaign_created: true`로 갱신. 이 항목까지 `true`가 되면 phase가 `live`로 넘어간다
(전이 규칙은 `state-schema.md` 2절).

---

## 5. D4 입찰 전환 (install_volume → in_app_action)

D1~D3 워밍업으로 activation 데이터가 충분히 쌓였다고 `daily-ops.md`의 룰이 판단하면, 같은
캠페인의 입찰을 activation 최적화로 바꾼다. **새 캠페인을 만들지 않고 기존 캠페인의 입찰만
바꾼다**(학습·설치 데이터를 유지하려고).

1. Google Ads → **캠페인** → 해당 App campaign 선택 → 왼쪽 **설정(Settings)**.
2. **입찰(Bidding)** 카드에서 초점을 **"인앱 액션을 수행할 가능성이 높은 사용자
   (In-app actions)"** 로 변경.
3. **대상 전환(target conversion):** 3절에서 가져온 **activation 이벤트**를 선택.
4. **목표 CPA(tCPA)** 값을 입력한다.
   - **tCPA를 얼마로 잡을지·정말 지금 전환할지의 판단은 `daily-ops.md`가 정한다**(실측 CPA
     기반). 이 문서는 "어디에 그 값을 입력하는가"의 위치만 안내한다.
5. 저장.

이 변경은 스키마의 **`campaign.bid_strategy` 값을 `install_volume` → `in_app_action`으로**
갱신하는 것과 1:1 대응한다. 콘솔에서 입찰을 바꿨으면 `challenge.yaml`의 이 필드도 함께 바꾼다.

> 전환 직후 하루 이틀은 배달량이 줄거나 CPA가 출렁일 수 있다(재학습 기간). 이는 정상이며,
> 하루치로 성급히 되돌리지 않는다 — 판단은 `daily-ops.md`.

---

## 6. 트러블슈팅

### 6-1. 전환이 안 찍힐 때 — 이 순서로 확인

전환 수가 0으로 멈춰 있으면 **아래·바깥 순서**(앱 → 연동 → 지연)로 하나씩 좁힌다.

1. **Firebase DebugView에서 이벤트부터 확인** — 앱에서 activation 이벤트가 실제로 발생하고
   Firebase에 도착하는가? 안 온다면 광고 문제가 아니라 SDK/로깅 문제다 → `sdk-recipes.md`의
   DebugView 절차로 먼저 해결.
2. **Firebase에서 "전환(키 이벤트)"으로 표시됐는지** — 3-1절 토글이 꺼져 있으면 Google Ads가
   가져오지 못한다.
3. **Google Ads 전환 가져오기 상태** — 목표 → 전환 → 요약에서 해당 전환 액션의 상태가
   "활성/기록 중"인지, "최근 전환 없음/비활성"인지 확인.
4. **어트리뷰션 지연** — 위가 다 정상인데도 숫자가 늦다면 지연일 수 있다. 설치·인앱 액션이
   전환으로 집계돼 콘솔에 뜨기까지 **최대 24~48시간** 걸린다. 오늘 발생한 activation이 오늘
   대시보드에 다 안 보이는 게 정상이다 — `/daily` 분석은 이 지연을 감안한다.

### 6-2. 캠페인 심사 지연

새 App campaign은 게시 후 **심사(검토)**를 거친다. 보통 1영업일 이내지만 더 걸릴 수 있다.
"검토 중" 상태 동안엔 노출이 없거나 적으니, 게시 첫날 노출이 0이라고 소재를 성급히 갈아엎지
않는다.

### 6-3. 일 예산의 최대 2배 소진 가능 (사전 고지)

Google은 트래픽이 많은 날 **일 예산의 최대 2배**까지 하루에 쓸 수 있다(대신 다른 날 덜 써서
한 달 평균은 설정한 일 예산에 수렴시킨다 — Google 정책). 즉 일 1만원 캠페인이 **어떤 날 최대
2만원**까지 소진될 수 있다.

- 7일 챌린지처럼 짧은 기간엔 "월 평균 수렴"이 다 일어나기 전에 끝나므로, **특정 일차의 지출이
  1만원보다 크게 튀어도 정상**임을 미리 알고 있어야 한다.
- 이 변동을 `/daily`에서 어떻게 해석하고 페이스를 재보정하는지는 `budget-math.md`가 담당한다 —
  여기서는 "2배까지 나갈 수 있다"는 사실 고지까지만.

---

## 참고 (2026-07 검증 시 확인한 최신 UI)

- App campaign 생성: 목표 **앱 프로모션** → 하위 유형 **앱 설치** → 플랫폼·앱 선택 → 위치/언어
  → 예산/입찰 순. 입찰 초점 드롭다운의 값이 **"설치 수(Install volume)"**, D4 전환 시
  **"인앱 액션(In-app actions)"**.
- Firebase→Google Ads 연결은 Firebase **프로젝트 설정 → 통합 탭 → Google Ads → 연결** 경로.
- 전환 가져오기는 Google Ads **목표 → 전환 → 요약 → 새 전환 액션 → 앱 → Firebase** 경로. 단,
  GA4 개편으로 "전환"이 **"키 이벤트"** 로, 메뉴 명칭이 바뀌어 있을 수 있다 — 그 경우 메뉴
  이름으로 검색하거나 최신 UI를 웹 검색으로 보완할 것.
