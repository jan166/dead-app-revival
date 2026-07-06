# 웹 SDK 레시피

> 최종 검증: 2026-07 — SDK API는 Context7로 확인했다. 버전이 올라가 시그니처가 다르면
> 각 라이브러리 공식 문서(패키지명으로 검색)를 우선한다.

`/growth-lab:implement`가 이 문서를 로드해 **사용자 웹앱 레포에 직접 코드를 심을 때** 쓰는
복붙 가능한 레시피다. 웹 트랙(`track: web`)은 전환 추적을 **GA4(gtag)**로 하고, 제품 분석은
Mixpanel 또는 Amplitude를 병행한다. 모바일은 `sdk-recipes.md`.

**역할 분담 — 이 문서에서 중복 서술하지 않는 것:**
- activation 이벤트 선택 기준·"1인 1회" 집계 **원칙**, 이벤트 네이밍(`_first`·snake_case)은
  `activation-design.md`. 여기서는 코드 구현만.
- GA4↔Google Ads 연결, activation을 **키 이벤트로 표시하고 전환으로 가져오는 콘솔 절차**,
  gtag 직접 전환 태그 대신 GA4 가져오기를 쓰는 이유는 `web-google-ads.md`. 여기서는 **GA4로
  이벤트를 보내는 코드**까지만 다룬다.
- 이벤트가 GA4·콘솔에 뜨는지 **어디서 보는지**는 `web-google-ads.md` 8-1절. 여기서는 그게
  실시간으로 뜨게 하는 **디버그 스위치 켜는 법**(7절)만 다룬다.
- 시크릿·환경변수 규칙 상세는 `state-schema.md` 6절.
- 스키마 필드명·값(`analytics: mixpanel | amplitude` + ga4 병행)은 `state-schema.md`가 단일 소스.

---

## 1. gtag / GA4 설치

전환 추적의 토대다. GA4 측정 ID(`G-XXXXXXX`)는 콘솔에서 발급받는다(`web-google-ads.md` 0절).

### Next.js (App Router) — `@next/third-parties`

```bash
npm install @next/third-parties
```

```tsx
// app/layout.tsx
import { GoogleAnalytics } from '@next/third-parties/google';

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ko">
      <body>{children}</body>
      <GoogleAnalytics gaId={process.env.NEXT_PUBLIC_GA_ID!} />
    </html>
  );
}
```

이 컴포넌트가 gtag 스크립트를 주입하고 `window.gtag`를 노출한다. **단, 소프트 네비게이션(SPA
라우트 변경) 시 page_view는 자동으로 다시 쏘지 않는다** — 5절에서 수동 처리한다.

### 일반 HTML (Next.js가 아닐 때)

모든 페이지 `<head>`에 넣는다. `G-XXXXXXX`를 실제 측정 ID로 바꾼다.

```html
<script async src="https://www.googletagmanager.com/gtag/js?id=G-XXXXXXX"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){ dataLayer.push(arguments); }
  gtag('js', new Date());
  gtag('config', 'G-XXXXXXX');
</script>
```

---

## 2. Google Ads 전환은 GA4 키 이벤트 가져오기 방식

이 챌린지는 사이트에 Google Ads 전환용 스니펫을 따로 심지 않고, **GA4로 보낸 activation 이벤트를
키 이벤트로 표시해 Google Ads가 가져가게** 한다(이유·콘솔 절차는 `web-google-ads.md` 2·3절).

즉 이 문서에서 할 일은 **activation 이벤트를 GA4로 정확히 한 번 보내는 것**뿐이다. GA4 이벤트
발송 코드는:

- Next.js: `sendGAEvent('event', '<이벤트명>', { ...params })`
- 일반 HTML: `window.gtag('event', '<이벤트명>', { ...params })`

두 방식(gtag 직접 전환 태그 vs GA4 가져오기)을 동시에 켜서 한 행동을 이중 집계하지 않는다
(`web-google-ads.md` 3-2절).

---

## 3. Mixpanel / Amplitude 초기화 + identify

제품 분석 SDK는 `challenge.yaml`의 `analytics` 값에 따라 하나만 쓴다.

### Mixpanel

```bash
npm install mixpanel-browser
```

```ts
import mixpanel from 'mixpanel-browser';

mixpanel.init(process.env.NEXT_PUBLIC_MIXPANEL_TOKEN!, { autocapture: true });

// 로그인·가입으로 사용자를 알게 된 순간 identify (익명 이벤트를 계정에 연결)
export function identifyUser(userId: string) {
  mixpanel.identify(userId);
}
```

### Amplitude

```bash
npm install @amplitude/analytics-browser
```

```ts
import * as amplitude from '@amplitude/analytics-browser';

amplitude.init(process.env.NEXT_PUBLIC_AMPLITUDE_API_KEY!);

export function identifyUser(userId: string) {
  amplitude.setUserId(userId);
}
```

---

## 4. activation 1회 로깅 (`trackActivationOnce`)

`localStorage` 플래그로 1회 가드하고, GA4(전환)와 Mixpanel/Amplitude(퍼널)에 **동시에** 보내며,
유저 프로퍼티 `has_activated`를 세팅한다. `pushup_unlock_first`는 예시이므로
`challenge.yaml`의 `activation.event` 값으로 바꾼다.

### Next.js + Mixpanel

```ts
// analytics.ts — 이벤트는 이 파일에서만 발송한다
import { sendGAEvent } from '@next/third-parties/google';
import mixpanel from 'mixpanel-browser';

mixpanel.init(process.env.NEXT_PUBLIC_MIXPANEL_TOKEN!, { autocapture: true });

export function trackActivationOnce(event: string) {
  const key = `activated_${event}`;
  if (localStorage.getItem(key)) return;           // 로컬 가드
  localStorage.setItem(key, '1');
  sendGAEvent('event', event);                     // → GA4 키 이벤트 → Google Ads 전환
  mixpanel.track(event);                           // → 퍼널 분석
  mixpanel.people.set({ has_activated: true });
}

export function trackOnboardingStep(n: number) {
  const event = `onboarding_step_${n}`;
  sendGAEvent('event', event);
  mixpanel.track(event);
}
```

### Next.js + Amplitude

```ts
// analytics.ts
import { sendGAEvent } from '@next/third-parties/google';
import * as amplitude from '@amplitude/analytics-browser';
import { Identify } from '@amplitude/analytics-browser';

amplitude.init(process.env.NEXT_PUBLIC_AMPLITUDE_API_KEY!);

export function trackActivationOnce(event: string) {
  const key = `activated_${event}`;
  if (localStorage.getItem(key)) return;
  localStorage.setItem(key, '1');
  sendGAEvent('event', event);                     // → GA4 → Google Ads 전환
  amplitude.track(event);                          // → Amplitude 퍼널
  amplitude.identify(new Identify().set('has_activated', true));
}

export function trackOnboardingStep(n: number) {
  const event = `onboarding_step_${n}`;
  sendGAEvent('event', event);
  amplitude.track(event);
}
```

> **일반 HTML(Next.js가 아닐 때):** `sendGAEvent('event', event)` 대신
> `window.gtag('event', event)`를 쓰고, Mixpanel/Amplitude 호출은 그대로 둔다.

---

## 5. SPA 라우트 변경 시 page_view 수동 발송 (Next.js App Router)

GA4는 첫 로딩 때 page_view를 한 번 보내지만, **App Router의 소프트 네비게이션(클라이언트 라우팅)
에서는 자동으로 다시 보내지 않는다.** 라우트가 바뀔 때마다 수동으로 쏘는 클라이언트 컴포넌트를
둔다:

```tsx
// components/GAPageView.tsx
'use client';
import { useEffect } from 'react';
import { usePathname, useSearchParams } from 'next/navigation';
import { sendGAEvent } from '@next/third-parties/google';

export function GAPageView() {
  const pathname = usePathname();
  const searchParams = useSearchParams();

  useEffect(() => {
    const query = searchParams.toString();
    sendGAEvent('event', 'page_view', {
      page_path: query ? `${pathname}?${query}` : pathname,
    });
  }, [pathname, searchParams]);

  return null;
}
```

`app/layout.tsx`에서 `<Suspense>`로 감싸 렌더한다(`useSearchParams`는 Suspense 경계가 필요):

```tsx
import { Suspense } from 'react';
// ...
<Suspense fallback={null}>
  <GAPageView />
</Suspense>
```

> 대안: GA4 콘솔의 **향상된 측정(Enhanced Measurement) → "브라우저 기록 이벤트 기반 페이지
> 변경"** 을 켜면 History API 변경을 GA4가 자동으로 페이지뷰로 잡는다. 수동 발송과 **둘 중
> 하나만** 써서 페이지뷰가 이중 집계되지 않게 한다.

---

## 6. 토큰 주입 규칙

클라이언트에서 읽는 값이므로 **`NEXT_PUBLIC_` 접두사 환경변수**로 주입한다(빌드 시 클라이언트
번들에 포함된다).

```bash
# .env.local  (git에 커밋하지 않는다)
NEXT_PUBLIC_GA_ID=G-XXXXXXX
NEXT_PUBLIC_MIXPANEL_TOKEN=...
NEXT_PUBLIC_AMPLITUDE_API_KEY=...
```

- GA 측정 ID·Mixpanel 토큰·Amplitude API 키는 **공개돼도 되는 게시용(publishable) 값**이라
  클라이언트 번들 노출이 정상이다. 반대로 서버 전용 시크릿(Mixpanel Service Account, Meta
  액세스 토큰 등)은 절대 `NEXT_PUBLIC_`으로 노출하지 않는다.
- 일반 HTML이면 측정 ID를 빌드 시 치환하거나 서버 템플릿에서 주입한다.
- 시크릿을 `.growth/`나 레포에 평문으로 두지 않는 규칙은 `state-schema.md` 6절이 단일 소스다.

---

## 7. 동작 확인 — GA4 디버그 켜기

콘솔에서 **어디를 보는지**(GA4 DebugView·실시간 보고서)는 `web-google-ads.md` 8-1절이 담당하고,
여기서는 그 화면에 이벤트가 실시간으로 뜨게 하는 **디버그 스위치**만 켠다.

- **개발 중 상시 디버그:** gtag 설정에 `debug_mode`를 켠다. 그러면 GA4 DebugView에 지금 브라우저의
  이벤트가 실시간으로 뜬다.

  ```ts
  // 일반 HTML
  gtag('config', 'G-XXXXXXX', { debug_mode: true });
  ```

  Next.js `@next/third-parties`처럼 config 옵션을 직접 못 넣는 경우엔, 크롬 확장
  **Google Analytics Debugger**를 켜면 같은 효과가 난다(코드 수정 없이).
- 배포 빌드에는 `debug_mode`를 남기지 않는다(디버그 트래픽이 실데이터에 섞인다).

이벤트가 DebugView에조차 안 뜨면 광고 문제가 아니라 이 문서(gtag/로깅)의 문제다 — gtag 설치
여부와 `sendGAEvent`/`window.gtag` 호출부터 되짚는다.
