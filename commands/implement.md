---
description: 분석 SDK를 앱 코드에 직접 심는다 — 설치·초기화·activation 1회 로깅·온보딩 이벤트를 앱 컨벤션에 맞춰 구현
argument-hint: (인자 없음 — challenge.yaml을 읽어 진행)
---

# /growth-lab:implement — SDK 직접 구현

`start`가 정한 activation 이벤트를 사용자 앱 코드에 실제로 심는다. 이 커맨드는 **절차만** 담고, 복붙 코드·API 시그니처는 references에 위임한다. references는 `${CLAUDE_PLUGIN_ROOT}/skills/growth-lab/references/`에 있다.

> **로드 규칙 (지연 로드):** 트랙에 맞는 레시피 **하나만** 읽는다 — `app` 트랙이면 `sdk-recipes.md`, `web` 트랙이면 `web-sdk-recipes.md`. 그중에서도 자기 스택·분석툴 조합에 해당하는 절만 본다.

> **정책 가드:** 이 커맨드는 돈을 쓰지 않는다. **토큰·API 키는 소스에 하드코딩하지 않는다** — 레시피의 토큰 주입 규칙(모바일 4절 / 웹 6절)을 따르고, 시크릿 취급은 `state-schema.md` 6절.

> **기본 태도:** 절차 중 질문이 오면(왜 로컬 플래그로 1회 가드하나 등) 먼저 답하고 절차로 복귀한다.

---

## 절차

### 1. 상태 확인

`.growth/challenge.yaml`을 읽는다.
- 없으면 → "먼저 `/growth-lab:start`로 챌린지를 시작하세요" 안내 후 종료.
- `phase`가 `implementing`이 아니면 → 현재 phase에 맞는 커맨드를 안내하고 종료(`console`→`/growth-lab:console`, `live`→`/growth-lab:daily`, `done`→회고 완료).

### 2. 스택 감지 검증

레포를 훑어 실제 스택을 확인하고, `challenge.yaml`의 `stack`과 대조한다.
- `package.json` — `react-native` 의존성 있으면 React Native, 없으면 웹(next/react).
- `pubspec.yaml` → Flutter · `*.xcodeproj`/`Package.swift` → Swift · `build.gradle`(+ Kotlin 소스) → Kotlin.

감지 결과가 `challenge.yaml`의 `stack`과 **다르면** 사용자에게 확인하고, 맞는 쪽으로 `stack`을 갱신한 뒤 진행한다.

### 3. SDK 구현 (레시피 로드)

트랙별 레시피를 로드한다.
- **[app]** `sdk-recipes.md` — 1절 매트릭스에서 자기 스택×트랙×분석툴 조합을 찾고, 그 조합의 3절 하위 절(3-1~3-8)만 본다. 공통 패턴은 2절.
- **[web]** `web-sdk-recipes.md` — gtag/GA4 설치(1절), 제품 분석 초기화(3절), activation 로깅(4절), Next.js면 SPA page_view(5절).

레시피를 참고해 **앱 코드 컨벤션에 맞춰 직접 구현**한다:
1. SDK 설치(패키지 추가)
2. 초기화(전환 추적 SDK + 제품 분석 SDK)
3. **activation 1회 로깅** — 로컬 플래그로 1인 1회 가드 + 유저 프로퍼티 `has_activated`. 이벤트명은 `challenge.yaml`의 `activation.event` 값을 넣는다(레시피의 `pushup_unlock_first`는 예시).
4. 온보딩 이벤트(`onboarding_step_N`)

**토큰은 하드코딩 금지** — 모바일 4절 / 웹 6절의 환경변수 주입 방식으로.

### 4. 동작 확인 + phase 전이

레시피 마지막 절(모바일 5절 / 웹 7절)의 **디버그 스위치**를 켜는 법을 안내하고, 콘솔에서 이벤트를 **어디서 보는지** 안내한다:
- **[app] android** → Firebase DebugView(`android-google-ads.md` 6-1절)
- **[app] ios** → Meta 테스트 이벤트 도구(`ios-meta.md` 2절)
- **[web]** → GA4 DebugView/실시간(`web-google-ads.md` 8-1절)

사용자가 "activation 이벤트가 도착하는 걸 확인했다"고 하면, `challenge.yaml`의 `phase`를 `console`로 갱신하고 **`/growth-lab:console`**을 안내한다. 이벤트가 안 잡히면 광고가 아니라 SDK/로깅 문제이므로 레시피의 초기화·토큰 주입부터 되짚는다.
