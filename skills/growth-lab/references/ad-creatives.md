# 광고 소재 가이드 + 영문 카피 예시

> 최종 검증: 2026-07 — 각 채널의 글자수·개수 규격은 바뀔 수 있다. 콘솔 입력란에 표시되는
> 실제 제한이 항상 우선이며, 표와 다르면 에이전트가 웹 검색으로 최신 규격을 확인할 것.

`/growth-lab:start`가 `plan.md`에 넣을 광고 카피와, `/growth-lab:console`에서 캠페인 소재
슬롯을 채울 때 쓰는 실제 문구를 만드는 문서다. 콘솔 가이드 3종(`android-google-ads.md`·
`ios-meta.md`·`web-google-ads.md`)이 "소재 슬롯을 채운다"고만 하고 넘긴 **문구 자체**를
이 문서가 담당한다.

**역할 분담 — 이 문서에서 중복 서술하지 않는 것:**
- 용어(UAC·CPI·RSA·CVR 등) 정의는 `glossary.md`.
- 소재를 어느 화면 어느 슬롯에 입력하는지(콘솔 클릭 경로)는 콘솔 가이드 3종. 이 문서는
  "무엇을 쓸까"까지만, "어디에 붙이나"는 그쪽.
- activation 이벤트가 무엇이고 왜 그게 핵심 가치인지는 `activation-design.md`. 카피의
  "약속"은 그 activation 순간을 문장으로 옮긴 것뿐이다(2절).
- 예산·표본·저CPI 지역 선택 근거는 `budget-math.md`. 이 문서가 "쉬운 영어"를 강조하는 이유가
  거기서 온다(2절).

---

## 1. 소재 규격 표 (2026-07 검증본)

세 채널의 텍스트 소재 규격이다. 아래 예시 카피(3절)는 **가장 빡빡한 제한(헤드라인 30자·
설명 90자)에 맞춰** 세 채널에 그대로 재사용할 수 있게 만들었다.

| 채널 | 헤드라인 | 설명/본문 | 개수 규칙 | 미디어 |
|---|---|---|---|---|
| **Google App campaign (UAC)**<br>`track: app` | **30자**/개 | 설명 **90자**/개 | 헤드라인 최대 5개(최소 2), 설명 최대 5개(최소 1) | 이미지 최대 20, 영상 최대 20 |
| **Meta 앱 홍보**<br>`platform: ios` | 헤드라인 **40자** | 기본 문구(primary text) **약 125자**에서 모바일 "더 보기" 컷, 링크 설명 25자 | 문구는 대개 1개 세트, 이미지/영상 다수 | 이미지·영상(비율별) |
| **Google 반응형 검색광고 (RSA)**<br>`track: web` | **30자**/개 | 설명 **90자**/개 | 헤드라인 최대 15개(최소 3), 설명 최대 4개(최소 2) | 검색광고라 텍스트 위주(이미지 없음) |

**규격 메모:**
- **개수는 많을수록 좋다.** UAC·RSA 모두 헤드라인/설명을 많이 넣을수록 플랫폼이 조합을 넓게
  실험한다. 예시는 헤드라인 5개·설명 3개를 주지만, RSA는 여유가 되면 헤드라인을 15개까지
  채우는 게 유리하다(각 문구가 **독립적으로 말이 되게** — 어느 조합으로 붙어도 자연스럽게).
- **Meta는 헤드라인이 40자까지**라 UAC/RSA용 30자 헤드라인은 그대로 들어간다. 기본 문구
  (primary text)는 125자를 넘겨도 잘리지 않지만 모바일에서 앞 ~125자만 보이므로 **핵심을 앞에** 둔다.
- 규격 출처(2026-07 조회): Google Ads Help(App campaign 소재·반응형 검색광고), Meta Business
  Help(광고 텍스트 베스트 프랙티스). 콘솔 입력란의 실시간 글자수 카운터가 최종 기준이다.

---

## 2. 카피 원칙

이 챌린지의 카피는 **저CPI 지역의 비원어민 사용자**에게 노출된다(왜 그 지역을 고르는지는
`budget-math.md`). 그래서 원칙이 일반 광고 카피와 조금 다르다.

1. **가치 제안은 하나만.** 한 소재에 기능을 여러 개 욱여넣지 않는다. "이 앱이 주는 단 하나의
   좋은 것"만 말한다. 조합 실험은 헤드라인을 여러 개 주는 것으로 하고, 한 문장은 한 메시지.
2. **행동 동사로 시작.** "Do", "Get", "Track", "Turn", "Start" 처럼 명령형 동사로 연다.
   "Our app helps you…" 같은 설명형보다 짧고 강하다.
3. **숫자로 구체화.** "빠르다"보다 "in 10 seconds", "많이"보다 "10 push-ups". 숫자는 비원어민도
   즉시 이해하고, 약속을 검증 가능하게 만든다.
4. **쉬운 영어 — 관용구·말장난 금지.** 독자가 영어 원어민이 아니다. 숙어(idiom), 말장난(pun),
   문화 레퍼런스, 어려운 단어를 피한다. 초등학생도 읽는 단어와 짧은 문장을 쓴다. (예: "crush
   your goals" ❌ → "reach your goal" ✓. "level up" 같은 관용 표현도 피한다.)
5. **activation 순간을 약속으로.** 가장 강한 카피는 `activation-design.md`가 정의한 "핵심 가치
   첫 경험" 순간을 그대로 문장으로 옮긴 것이다. 예: 푸시업 잠금 앱의 activation이 "첫 잠금
   해제"라면 카피는 **"Do 10 push-ups to unlock TikTok."** 설치가 아니라 **사용자가 곧 하게 될
   그 행동**을 약속한다.

---

## 3. 예시 카피 세트 4종 (영문 완성본)

아래는 그대로 복사해 쓸 수 있는 완성본이다. **모든 헤드라인 ≤30자, 모든 설명 ≤90자**로 세어
확인했다(뒤 괄호는 공백 포함 글자수). UAC·RSA에 그대로, Meta에는 헤드라인을 그대로 쓰고 설명
중 하나를 기본 문구로 쓰면 된다.

### 3-1. 푸시업 스크린락 앱 (activation: 첫 잠금 해제)

**헤드라인**
1. `Do 10 Push-Ups to Unlock` (24)
2. `Turn Your Phone Into a Gym` (26)
3. `Exercise Before You Scroll` (26)
4. `Get Fit Every Time You Unlock` (29)
5. `Move to Unlock Your Phone` (25)

**설명**
1. `Set push-ups as your screen lock. Do 10 to open your phone and stay fit daily.` (78)
2. `No more endless scrolling. Earn every unlock with a quick workout.` (66)
3. `Build a daily habit in seconds. Just 10 push-ups opens your phone.` (66)

### 3-2. AI 아침 저널 앱 (activation: AI 요약 첫 열람)

**헤드라인**
1. `Write 3 Lines Each Morning` (26)
2. `Let AI Sum Up Your Day` (22)
3. `Start Your Morning Clear` (24)
4. `Your Journal, Summarized by AI` (30)
5. `Turn Thoughts Into Clarity` (26)

**설명**
1. `Write a few lines each morning. AI reads them and shows you a clear summary.` (76)
2. `See your day in one short summary. Understand your mind in 30 seconds.` (70)
3. `No long writing. Just a few lines, and AI does the rest for you.` (64)

### 3-3. 냉장고 레시피 앱 (activation: 첫 레시피 생성)

**헤드라인**
1. `Turn Leftovers Into Dinner` (26)
2. `Get a Recipe in 10 Seconds` (26)
3. `Cook With What You Have` (23)
4. `Add 3 Foods, Get a Recipe` (25)
5. `Stop Wasting Food Tonight` (25)

**설명**
1. `Type in what is in your fridge. Get a simple recipe you can cook right now.` (75)
2. `No more empty-fridge stress. Add your foods and cook something good.` (68)
3. `Save money and time. Make meals from the food you already own.` (62)

### 3-4. 습관 트래커 웹 SaaS (activation: 첫 습관 기록)

**헤드라인**
1. `Build Habits That Stick` (23)
2. `Track Your First Habit Today` (28)
3. `See Your Streak Grow Daily` (26)
4. `Start in Under 1 Minute` (23)
5. `One Habit. One Day. Start Now` (29)

**설명**
1. `Add your first habit and check it off today. Watch your streak grow each day.` (77)
2. `Simple habit tracking that works. Set one goal and start in under a minute.` (75)
3. `No complex setup. Track daily habits and build a routine that lasts.` (68)

> 이 예시들은 4개 제품 유형의 **틀**이다. 실제 앱의 이름·구체 기능에 맞게 숫자와 명사를
> 바꿔 쓰고, activation 이벤트(`challenge.yaml`의 `activation.event`)가 무엇이냐에 따라
> "약속"의 동사를 조정한다(2절 원칙 5).

---

## 4. 이미지/영상 가이드

저예산 1인 개발자가 디자이너 없이 만들 수 있는 선까지만 다룬다.

- **스크린샷 기반이 기본.** 별도 일러스트·모델 촬영 없이, **실제 앱 화면 캡처 + 한 줄 오버레이
  텍스트**가 가장 빠르고 정직하다. 사용자가 광고에서 본 화면을 앱에서 그대로 만나야 이탈이
  줄기 때문이다.
  - 오버레이 한 줄은 3절 헤드라인 중 하나를 그대로 쓴다(약속 = activation 순간).
  - 화면은 activation 직전/직후 장면(예: 잠금 해제 성공 화면, 생성된 레시피 화면)이 가장 강하다.
- **무료 도구로 충분.** [Canva](https://www.canva.com) 같은 무료 툴에 스크린샷을 올리고 텍스트
  한 줄, 앱 아이콘, 배경색만 얹으면 된다. UAC는 세로/가로/정사각 여러 비율을 넣을수록
  좋으므로, 같은 스크린샷을 비율만 바꿔 2~3장 만든다. (필요 비율은 콘솔 소재 슬롯에 표시된다 —
  콘솔 가이드 3종 참조.)
- **영상은 있으면 보너스.** 짧은 화면 녹화(설치→activation까지 10초 이내)를 넣으면 UAC가
  조합을 넓게 실험한다. 없으면 이미지만으로도 캠페인은 돌아간다 — 첫 사이클에 영상까지
  무리해서 만들 필요는 없다.
- **범위 밖:** 이미지·영상의 **자동 생성은 이 챌린지 범위 밖**이다. 이 문서는 텍스트 카피
  완성본과 "스크린샷으로 직접 만드는 원칙"까지 제공하고, 소재 파일 생성은 사용자가 무료
  도구로 수동으로 한다.
