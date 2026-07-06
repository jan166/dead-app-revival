---
description: 챌린지 회고 — 퍼널 이탈·리텐션·실측 vs 가정을 종합해 report.md를 만들고 다음 사이클을 견적한다
argument-hint: (선택) 붙여넣을 리텐션 데이터 — 없으면 커맨드가 요청
---

# /growth-lab:review — 회고

챌린지 종료 후 7일치를 종합해 배운 것·제품 개선 백로그·다음 사이클 견적을 리포트로 남긴다. 이 커맨드는 **절차만** 담고, 해석 방법론은 `retention-review.md`에 위임한다. references는 `${CLAUDE_PLUGIN_ROOT}/skills/growth-lab/references/`에 있다.

> **로드 규칙 (지연 로드):** `retention-review.md`(방법론)와 필요 시 `analytics-dashboards.md` 3절(읽는 법)만 로드한다. 견적 수식은 `budget-math.md` 5절, report 골격은 `state-schema.md` 5절을 그때 참조한다. 콘솔 세팅 가이드·SDK 레시피는 이 단계에서 열지 않는다.

> **정책 가드:** 이 커맨드는 돈을 쓰지 않는다. 다음 사이클 견적은 **제안**일 뿐 실제 집행이 아니다.

> **기본 태도:** 절차 중 질문이 오면 먼저 답하고(용어는 `glossary.md`) 절차로 복귀한다.

---

## 절차

### 1. 상태 + 로그 로드

`.growth/challenge.yaml`과 `.growth/logs/*.md` 전체를 읽는다. `challenge.yaml`이 없으면 `/growth-lab:start` 안내 후 종료. `retention-review.md`를 로드한다. (phase가 아직 `live`라도, 종료일이 지났으면 회고를 진행한다.)

### 2. 리텐션 데이터 요청

리텐션 수치를 확보한다:
- `api.mixpanel_configured`가 `true`면 Mixpanel 쪽 조회로 보완할 수 있음을 안내하고,
- 기본은 사용자에게 **분석 대시보드의 리텐션 차트 수치를 붙여넣어** 달라고 요청한다(`analytics-dashboards.md`에서 만든 Retention 리포트의 D1·D7 등).

### 3. 종합 분석

`retention-review.md` 절차로:
- **퍼널 이탈** — 2절 진단 질문으로 **가장 크게 새는 한 칸**을 특정한다(읽는 법 `analytics-dashboards.md` 3-1절).
- **리텐션 커브** — 1절 보수적 밴드(저CPI 전제)와 대조해 모양을 해석한다. 표본이 얇으면 경고를 붙인다(`budget-math.md` 2절).
- **실측 vs 가정** — D7 로그의 누적 지표·실측 CPI/CPC·activation rate를 `challenge.yaml`의 초기 `assumptions` 및 `start`의 검증 가능/불가능 목록과 대조한다.

### 4. report.md 생성

`.growth/report.md`를 `state-schema.md` 5절 골격(`# 요약` / `## 퍼널 결과` / `## 리텐션` / `## 배운 것` / `## 제품 개선 백로그` / `## 다음 사이클 견적`)으로 만든다. 각 섹션은 `retention-review.md` 3절 절차로 채운다:
- **제품 개선 백로그** — 5절 규칙대로 **이탈이 가장 큰 지점 딱 1개**를 1순위로(그 외는 후보 목록만).
- **다음 사이클 견적** — 4절 + `budget-math.md` 5절 수식으로 미국 타깃 규모 확대 시 예산·기간·기대 CPA를 역산하고(budget-math.md 5절의 미국 CPI 경고 포함), BM 손익분기 감각치를 방향만 제시한다.

### 5. phase 전이 + 마무리

`challenge.yaml`의 `phase`를 `done`으로 갱신한다. 완주를 축하하고, 백로그 1순위를 반영한 다음 사이클을 제안한다(새 사이클은 `.growth/` 백업/정리 후 다시 `/growth-lab:start`).
