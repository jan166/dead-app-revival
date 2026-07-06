---
description: D1~D7 일일 체크인 — 지표 수집 후 campaign-analyst로 분석하고 D4 분기·이상 신호를 판단해 로그를 남긴다
argument-hint: (선택) 붙여넣을 지표 — 없으면 커맨드가 요청
---

# /growth-lab:daily — 일일 체크인

라이브 기간의 하루치 지표를 모아 분석하고, 판단을 로그로 남긴다. 이 커맨드는 **절차와 라우팅만** 담는다 — 실제 판단 룰은 `campaign-analyst` 서브에이전트가 `daily-ops.md`로 수행한다. references는 `${CLAUDE_PLUGIN_ROOT}/skills/growth-lab/references/`에 있다.

> **로드 규칙 (지연 로드):** 이 커맨드 자체는 `challenge.yaml`과 (API 연동 시) `api-integration.md`만 로드한다. 판단 문서(`daily-ops.md`·`budget-math.md`)는 **campaign-analyst가 읽는다** — 메인 컨텍스트로 끌어오지 않는다. D4 입찰 전환 시에만 트랙별 콘솔 가이드 1개를 로드한다(5단계).

> **정책 가드:** 입찰 전환·예산 증액 등 **돈·설정을 바꾸는 행동은 사용자가 직접** 실행한다(안내만). API curl 실행 시 **토큰 값을 화면에 출력하지 않는다** — 환경변수 참조 형태로만(`state-schema.md` 6절 / `api-integration.md` 0절).

> **기본 태도:** 절차 중 질문이 오면 먼저 답하고(용어는 `glossary.md`) 절차로 복귀한다.

---

## 절차

### 1. 상태 확인 + 일차 계산

`.growth/challenge.yaml`을 읽는다.
- 없으면 → `/growth-lab:start` 안내 후 종료. `phase`가 `live`가 아니면 → 현재 phase 커맨드 안내 후 종료.
- 일차 **N = 오늘 − `schedule.start_date` + 1** (로그 파일명 `d{N}.md`·해설용).
- **종료 판정은 `end_date` 단일 기준**: 오늘이 `schedule.end_date`보다 **뒤면** → "챌린지 종료. `/growth-lab:review`로 회고하세요" 안내 후 종료. (오늘이 `end_date` 당일이면 마지막 일차이므로 진행한다.)

### 2. 지표 수집

- `api.mixpanel_configured`가 `true`면 `api-integration.md` 1절 curl로 activation 일별 카운트를 직접 조회한다. `api.meta_configured`가 `true`(ios 전용)면 2절 curl로 광고 지표를 조회한다. **토큰은 환경변수에서 참조, 값 출력 금지.**
- 부족한 지표만 사용자에게 요청한다: "Google Ads(또는 Meta/GA4) 캠페인 화면의 숫자와 {분석툴}의 activation 수를 붙여넣어 주세요(스크린샷·CSV도 가능)". 연동이 전혀 없으면 전부 붙여넣기로 받는다.

### 3. campaign-analyst 호출

**Task 도구로 `campaign-analyst` 서브에이전트**를 호출한다. 프롬프트에 다음 4가지를 포함한다:
1. **원시 지표 입력** — 2단계에서 모은 붙여넣기 텍스트/스크린샷/CSV 또는 API 조회 JSON.
2. **`.growth/challenge.yaml`의 절대 경로.**
3. **오늘의 일차 `D{N}`.**
4. **플러그인 references 디렉터리 경로** — `${CLAUDE_PLUGIN_ROOT}/skills/growth-lab/references/`.

서브에이전트는 지표를 표준 셋으로 정규화하고 `daily-ops.md` 룰로 판단한 구조화 YAML(`metrics`/`alerts`/`judgment`/`recommendation`/`budget_recalc`)을 반환한다.

### 4. 결과 해설

반환 YAML을 **초보 눈높이로** 풀어 설명한다. 용어가 나오면 `glossary.md`를 참조 안내한다. `alerts`가 있으면 **가장 먼저** 다룬다. 비율 지표에 표본 경고가 붙어 있으면 그대로 전달한다(단정 금지).

### 5. D4 입찰 전환 안내 (해당 시)

오늘이 **D4**이고 campaign-analyst의 판단이 "입찰 전환"이면, 트랙별 콘솔 가이드의 전환 절을 로드해 **사용자가 직접** 실행하도록 안내한다:
- **[app] android** → `android-google-ads.md` 5절 · **[app] ios** → `ios-meta.md` 5절 · **[web]** → `web-google-ads.md` 6절.

사용자가 전환을 실행했으면 `challenge.yaml`의 `campaign.bid_strategy`를 새 값(`in_app_action` / `conversion_volume`)으로 갱신한다. 미달이면 판정 트리 결과(트래킹/제품/광고/표본)를 전달만 하고, 돈이 드는 대응은 선택지로 제시한다.

### 6. 로그 기록 + 가정 갱신

`.growth/logs/d{N}.md`를 `state-schema.md` 4절 포맷으로 작성한다(입력 지표 YAML · 분석 · 결정·다음 액션 세 블록, 값 미상은 `missing`). 실측 CPI/CPC·activation rate로 `challenge.yaml`의 `assumptions`를 갱신한다(`budget-math.md` 4절 재보정). 마지막으로 다음 일차 또는 종료 시 `/growth-lab:review`를 예고한다.
