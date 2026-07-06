---
description: 7일 activation 검증 챌린지를 시작한다 — 트랙 인터뷰·activation 정의·예산 타당성·소재·계획서(.growth/) 생성
argument-hint: (인자 없음 — 인터뷰로 진행)
---

# /growth-lab:start — 챌린지 시작

일 1만원×7일 activation 검증 챌린지를 설계하고 `.growth/` 상태를 만든다. 이 커맨드는 **절차만** 담고, 도메인 지식은 아래 references 문서에 위임한다. references는 플러그인 루트 기준 `${CLAUDE_PLUGIN_ROOT}/skills/growth-lab/references/`에 있다.

> **로드 규칙 (지연 로드):** 트랙이 정해지기 전(2단계)에는 references를 읽지 않는다. 트랙이 정해지면 그 트랙에 필요한 문서만 읽는다 — `app` 트랙이면 `web-*.md`를 열지 않고, `web` 트랙이면 `sdk-recipes.md`(모바일)를 열지 않는다.

> **정책 가드:** 이 커맨드는 돈을 쓰지 않는다(계획·문서 생성까지만). 결제·게시·입찰은 이후 `console`/`daily` 단계에서 **사용자가 직접** 한다.

> **기본 태도:** 이 절차 중 언제든 사용자가 질문하면(용어·수치·이유 등) 먼저 답하고 — 필요하면 `glossary.md`를 참조 안내 — 그다음 하던 절차로 돌아온다.

---

## 절차

### 1. 진행 중 챌린지 확인

현재 레포에 `.growth/challenge.yaml`이 이미 있으면, 새로 시작하지 않는다. `phase` 값을 읽어 "이미 진행 중인 챌린지가 있습니다"를 알리고, 현재 phase에 맞는 다음 커맨드를 안내한 뒤 **종료**한다.

- `implementing` → `/growth-lab:implement`
- `console` → `/growth-lab:console`
- `live` → `/growth-lab:daily`
- `done` → 회고 완료. 새 사이클을 원하면 `.growth/`를 백업/정리 후 다시 `start`.

파일이 없으면 아래로 진행한다.

### 2. 트랙 선택 + 인터뷰

먼저 **AskUserQuestion**으로 트랙을 고르게 한다: **모바일 앱** vs **웹앱**. 트랙이 정해진 뒤에만 해당 트랙 references를 로드한다(위 로드 규칙).

트랙이 정해지면 이어서 인터뷰한다(한 번에 몰아 묻지 말고, 자연스럽게):

- **공통:** 제품 설명(1~3문장), 분석 툴(`mixpanel` | `amplitude`), 일 예산(기본 10,000원), 기간(기본 7일)
- **[app]** 플랫폼(`android` | `ios`), 스토어 URL, 기술 스택(react-native / flutter / swift / kotlin)
- **[web]** 사이트 URL, 기술 스택(nextjs / react / 기타 실제 스택 문자열)

`analytics`·`stack`·`platform` 등 필드값·허용값은 `state-schema.md` 1절을 단일 소스로 따른다.

### 3. [web 전용] 사이트 분석

`web` 트랙이면 사이트 URL을 **WebFetch**로 연다(실패하면 Playwright로 재시도). 페이지 구조·주요 CTA·가입/전환 흐름을 요약한다. 이 요약은 4단계 activation 후보 도출과, 나중에 `web-google-ads.md` 7절(랜딩 체크포인트)의 사전 점검에 쓰인다. `app` 트랙이면 이 단계를 건너뛴다.

### 4. activation 이벤트 정의

`activation-design.md`를 로드한다. 1절의 세 질문으로 제품에 맞는 activation 후보를 도출하고, 3절 네이밍 컨벤션(`snake_case`, `_first` 접미사)으로 이벤트명을 정한다. 4절 예시 매핑을 참고한다. **왜 이 이벤트인지(rationale)를 함께 제시**하고, 사용자에게 확인받는다(사용자가 수정하면 반영).

### 5. 예산 타당성 사전 추정

`budget-math.md`를 로드한다. 1절 벤치마크 표에서 트랙별 초기 가정(`cpi_range`[app] / `cpc_range`[web], `activation_rate_range`)을 잡고, 3절 사전 추정 절차의 수식으로 계산한다. 3절 "출력 형식"대로 **검증 가능 / 검증 불가능 목록**을 사용자에게 제시한다. (수식·환율을 이 커맨드에 복제하지 말고 문서를 따른다.)

### 6. 광고 소재 카피 생성

`ad-creatives.md`를 로드한다. 2절 원칙으로, 4단계에서 정한 activation 순간을 "약속"으로 옮긴 **영문 카피 세트**를 만든다. 채널은 트랙에 맞춰 1절 규격을 따른다:

- **[app] android** → Google App campaign(UAC)
- **[app] ios** → Meta 앱 홍보
- **[web]** → Google 반응형 검색광고(RSA)

3절 예시 세트를 틀로 삼되 실제 제품의 이름·숫자에 맞게 조정한다.

### 7. `.growth/` 생성

`state-schema.md` 1절 템플릿으로 `.growth/challenge.yaml`을 만든다:

- `phase: implementing`
- `schedule.duration_days`에 인터뷰의 **기간**(기본 7)을 기록한다. `start_date`/`end_date`는 아직 비워 둔다 — `console`이 게시일에 확정한다.
- `checklist`는 **트랙(및 platform)별 항목만** 넣는다 — `state-schema.md` 3절의 해당 블록(app/android · app/ios · web)을 그대로. 다른 트랙 항목을 섞지 않는다.
- `assumptions`는 5단계에서 잡은 값. 트랙에 맞는 키만(`cpi_range`[app] / `cpc_range`[web]).
- `campaign.d4_rule`은 `threshold: 10`, `metric: daily_activations`. `bid_strategy`는 초기값(app `install_volume` / web `click_volume`).
- `api.*`는 모두 `false`(연동은 `console`의 선택 단계). **토큰·시크릿은 어떤 파일에도 쓰지 않는다** — `state-schema.md` 6절.

이어서 `.growth/plan.md`(계획서)를 만든다: activation 정의·이유, 예산 분석(검증 가능/불가능), 캠페인 설계, 6단계 소재 카피, D1~D7 체크리스트.

### 8. .gitignore 선택 + 다음 단계 안내

**AskUserQuestion**으로 `.growth/`를 레포의 `.gitignore`에 넣을지 묻는다(공개 레포일 수 있으므로). 선택을 반영한다. 마지막으로 다음 단계 **`/growth-lab:implement`**를 안내한다.
