---
description: 광고·분석 콘솔 세팅을 화면 단위로 동반한다 — 트랙별 체크리스트를 한 항목씩 채우고 phase를 live로 넘긴다
argument-hint: (인자 없음 — 미완료 항목부터 재개)
---

# /growth-lab:console — 콘솔 세팅 동반

전환 추적 연동·캠페인 생성·분석 대시보드를 콘솔에서 세팅하도록 화면 단위로 안내한다. 이 커맨드는 **절차만** 담고, 클릭 경로는 콘솔 가이드에 위임한다. references는 `${CLAUDE_PLUGIN_ROOT}/skills/growth-lab/references/`에 있다.

> **로드 규칙 (지연 로드):** 트랙·플랫폼에 맞는 콘솔 가이드 **1개만** 로드한다 — `app`+`android`→`android-google-ads.md`, `app`+`ios`→`ios-meta.md`, `web`→`web-google-ads.md`. 여기에 `analytics-dashboards.md`(공통)를 더한다. 다른 트랙 가이드는 열지 않는다.

> **정책 가드:** **돈이 나가는 단계(결제 프로필 등록·캠페인 게시)는 에이전트가 대신 누르지 않는다.** 화면·경로를 안내만 하고, 게시 버튼은 사용자가 확인 후 직접 누른다(콘솔 가이드의 ⚠️ 규율).

> **기본 태도:** 절차 중 질문이 오면 먼저 답하고(용어는 `glossary.md`) 절차로 복귀한다.

---

## 절차

### 1. 상태 확인 + 가이드 로드

`.growth/challenge.yaml`을 읽는다.
- 없으면 → `/growth-lab:start` 안내 후 종료. `phase`가 `console`이 아니면 → 현재 phase에 맞는 커맨드 안내 후 종료.
- 트랙·플랫폼에 맞는 콘솔 가이드 1개 + `analytics-dashboards.md`를 로드한다(위 로드 규칙).

### 2. checklist 미완료 항목 채우기 (재개 가능)

`challenge.yaml`의 `checklist`에서 **`false`인 항목을 정의 순서대로** 하나씩 처리한다. 항목→가이드 절 매핑:

- **[app] android** (`android-google-ads.md`): `firebase_linked`(2절) → `conversion_imported`(3절, 집계 "1회"까지) → `campaign_created`(4절) → `analytics_dashboard_created`(`analytics-dashboards.md`)
- **[app] ios** (`ios-meta.md`): `fb_sdk_verified`(2-1절) → `app_events_visible`(2-2절) → `campaign_created`(4절) → `analytics_dashboard_created`(`analytics-dashboards.md`)
- **[web]** (`web-google-ads.md`): `ga4_installed`(0절) → `ads_conversion_linked`(1·2·3절, 집계 "1회"까지) → `campaign_created`(5절) → `analytics_dashboard_created`(`analytics-dashboards.md`)

각 항목마다: 해당 절의 클릭 단위 안내 → 사용자가 "완료" 응답 → `challenge.yaml`의 그 항목을 `true`로 갱신 → 다음 항목으로. **중간에 세션이 끊겨도 다음 호출 때 여전히 `false`인 첫 항목부터 재개**한다(그래서 매 항목마다 즉시 갱신하는 게 중요하다).

분석 대시보드 항목은 `analytics_dashboard_created`이며 트랙 무관 공통이다 — `analytics`가 `mixpanel`이면 `analytics-dashboards.md` 1절, `amplitude`면 2절 절차로 퍼널+리텐션 리포트를 만들어 한 보드에 모은다(1-4절/2-4절 지점에서 `true`).

### 3. (선택) API 연동 안내

사용자가 매일 지표를 직접 조회하고 싶어 하면 `api-integration.md`를 안내한다(선택이며, 안 해도 붙여넣기로 진행 가능하다는 점을 명확히). 테스트 호출이 실제 데이터를 반환하면 해당 플래그를 갱신한다 — `api.mixpanel_configured`(1절, 모든 트랙) / `api.meta_configured`(2절, `platform: ios` 전용). **토큰 값은 어떤 파일에도 쓰지 않는다**(`state-schema.md` 6절).

### 4. phase 전이

`checklist`의 **모든 항목이 `true`**가 되면(전이 규칙 `state-schema.md` 2절):
- `phase`를 `live`로 갱신.
- `schedule.start_date`를 **캠페인 게시일**로 확정(사용자가 게시한 날짜)하고, **`schedule.end_date = start_date + (duration_days − 1)`도 함께 세팅**한다(예: 게시일 2026-07-06 + 7일 → end_date 2026-07-12). 이 `end_date`가 이후 `daily`의 종료 판정 단일 기준이다.
- "내일부터 매일 **`/growth-lab:daily`**로 체크인하세요"를 안내한다.
