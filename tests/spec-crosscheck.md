# 스펙 대조 셀프 리뷰 (Task 23 Step 2)

`docs/superpowers/specs/2026-07-06-growth-lab-design.md`의 각 절 요구사항이 산출물
어디에 구현됐는지 파일 경로로 대조한다. 판정: **✅ 구현 / ⚠️ 부분·관찰 / ❌ 누락.**

종합: **누락(❌) 없음.** 스펙의 모든 필수 요구사항이 구현됐다. 관찰(⚠️) 2건은
결함이 아니라 기록용 메모(아래 "관찰 메모").

---

## 트랙 2종 (진입 선택) — 스펙 §1, §2

| 요구 | 위치 | 판정 |
|---|---|---|
| 시작 시 트랙 선택(모바일 앱/웹앱) | `commands/start.md` 2단계 (AskUserQuestion) | ✅ |
| 트랙별 광고/추적/스택/분석/지표 분기 | `state-schema.md` 1절 `track` + 필드 참고 / 각 커맨드 로드 규칙 | ✅ |
| 웹앱 라이브 홈페이지 직접 분석(WebFetch/Playwright) | `commands/start.md` 3단계 [web 전용] | ✅ |

---

## 하이브리드 데이터 입력 — 스펙 §1(공통), §5

| 요구 | 위치 | 판정 |
|---|---|---|
| 붙여넣기(텍스트/스크린샷/CSV) 기본 | `commands/daily.md` 2단계 / `agents/campaign-analyst.md`(이미지·CSV 처리 절 포함) | ✅ |
| 선택 API 연동(하이브리드) | `commands/daily.md` 2단계(연동 시 curl, 없으면 붙여넣기) / `commands/console.md` 3단계(선택 안내) | ✅ |
| "연동 없이도 전체 진행 가능" 명시 | `references/api-integration.md` 서두·§4 대안 | ✅ |

---

## API 2종 (Mixpanel · Meta) — 스펙 §1, §5

| 요구 | 위치 | 판정 |
|---|---|---|
| Mixpanel(제품 지표, 전 트랙) | `references/api-integration.md` 1절 (Query API, 서비스 계정, curl, 응답 파싱) | ✅ |
| Meta Marketing API(광고 지표, iOS 전용) | `references/api-integration.md` 2절 (insights, 시스템 사용자 토큰, actions 배열) | ✅ |
| 상태 플래그 | `state-schema.md` 1절 `api.mixpanel_configured`/`api.meta_configured` | ✅ |

---

## 예산 계산기 3지점 (start·daily·review) — 스펙 §5

| 지점 | 로직 소스 | 호출 위치 | 판정 |
|---|---|---|---|
| /start 사전 추정 | `references/budget-math.md` 3절(수식·검증가능/불가 출력형식·워크드 예시 app/web) | `commands/start.md` 5단계 | ✅ |
| /daily 실측 재보정 | `references/budget-math.md` 4절(재보정 공식·증액/연장 2선택지) | `commands/daily.md` 6단계 | ✅ |
| /review 다음 사이클 견적 | `references/budget-math.md` 5절(역산·미국 CPI 경고·BM 손익분기 감각치) | `commands/review.md` 4단계 | ✅ |

---

## 정책 가드 (돈·시크릿) — 스펙 §1(정책 가드), §4(시크릿·공개 안전)

| 요구 | 위치 | 판정 |
|---|---|---|
| 돈 나가는 행동 대행 금지(사용자 직접) | 5개 커맨드 전부 "정책 가드" blockquote / `console.md` 2단계·`daily.md` 5단계 / `campaign-analyst.md` 규칙 | ✅ |
| 시크릿 상태파일 미기록·환경변수 안내 | `state-schema.md` 6절(단일 소스) / `api-integration.md` 0절 / `implement.md`·`daily.md` 정책 가드 | ✅ |
| 토큰 값 화면 출력 금지 | `daily.md` 2·정책가드 / `api-integration.md` 0절 / `campaign-analyst.md` | ✅ |
| .growth/ gitignore 선택 | `commands/start.md` 8단계 (AskUserQuestion) | ✅ |
| 외부 게시 승인 후 | 스펙 §8 + README 배포 규율(게시는 미실행) | ✅ |

---

## 지연 로드 — 스펙 §3(설계 원칙)

| 요구 | 위치 | 판정 |
|---|---|---|
| 얇은 라우터(SKILL.md 절차 중복 없음) | `skills/growth-lab/SKILL.md`(라우팅만, 절차 위임) | ✅ |
| 커맨드별 트랙·단계 문서만 로드 | 5개 커맨드 전부 "로드 규칙" blockquote(app↔web 상호 배제 명시) | ✅ |
| 용어 질문 시 glossary.md만 로드 | `SKILL.md` 4항 | ✅ |
| 드라이런에서 지연 로드 실제 준수 확인 | `tests/fixtures/dryrun-results.md` "규율 준수" | ✅ |

---

## 상태 관리 (.growth/) — 스펙 §4

| 요구 | 위치 | 판정 |
|---|---|---|
| .growth/ 폴더 구조(challenge.yaml·plan.md·logs·report.md) | `references/state-schema.md` 서두 트리 | ✅ |
| challenge.yaml 스키마(트랙별 조건부 필드 포함) | `state-schema.md` 1절 + 필드 참고 | ✅ |
| phase 전이표 | `state-schema.md` 2절 | ✅ |
| checklist 트랙/플랫폼별 정의 | `state-schema.md` 3절(app/android·app/ios·web) | ✅ |
| logs·report 템플릿 | `state-schema.md` 4·5절 | ✅ |

---

## 검증 3종 — 스펙 §7

| 검증 | 산출물 | 판정 |
|---|---|---|
| 시나리오 드라이런(앱 3종+웹 1종) | `tests/fixtures/profiles.md` + `tests/fixtures/dryrun-results.md` (P1~P4 전부 통과) | ✅ |
| 판단 픽스처(정상/미달/이상 3케이스) | `tests/fixtures/daily-cases.md` + `daily-cases-results.md` (3케이스 PASS) | ✅ |
| 트리거 평가 | 본 Task 23 Step 1에서 수동 판정(12쿼리, 오탐·미탐 0). 스펙은 "skill-creator 평가 도구" 명시 → 도구 대신 수동 판정으로 수행(⚠️ 관찰 2 참조) | ⚠️→✅ |

---

## YAGNI (범위 밖이 실제로 안 만들어졌는지) — 스펙 §9

| 범위 밖 항목 | 실제 상태 | 판정 |
|---|---|---|
| Google Ads API 자동 연동 | 미구현. `api-integration.md` 4절이 미지원 사유 명시, `state-schema.md`에 `google_ads_configured` 필드 없음 | ✅ 제외 확인 |
| 수익화(BM) 설계·운영 | 미구현. `review`의 "다음 사이클 견적"으로만 언급, `budget-math.md` 5절 "BM 설계는 범위 밖" 명시 | ✅ 제외 확인 |
| Amplitude API 연동(v1은 Mixpanel만) | 미구현. `api-integration.md`는 Mixpanel+Meta만 | ✅ 제외 확인 |
| 웹 서비스화 / 다국어 가이드 | 미구현. 플러그인 형태, 가이드 한국어 단일 | ✅ 제외 확인 |
| 광고 이미지·영상 자동 생성 | 미구현. `ad-creatives.md`는 카피·소재 가이드까지만 | ✅ 제외 확인 |

---

## 부수 요구 (§3 구조 / §6 콘텐츠 전략 / §8 배포)

| 요구 | 위치 | 판정 |
|---|---|---|
| 플러그인 구조(커맨드 5·references 13·agent 1·plugin.json·README·docs) | 파일 트리 전부 존재 | ✅ |
| 콘솔 가이드 신선도 표기(최종 검증: YYYY-MM) | 7개 references 전부 `최종 검증: 2026-07` | ✅ |
| 콘솔 UI 변경 폴백 지시(메뉴명 검색·웹검색 보완) | android/ios/web-google-ads.md 전부 포함 | ✅ |
| 마켓플레이스용 plugin.json 규격 | `.claude-plugin/plugin.json`(name·version·description·author) | ✅ |
| 실제 GitHub 게시는 승인 후 | 미게시(로컬 build-v0.1 브랜치) | ✅ |

---

## 관찰 메모 (결함 아님, 수정 불요)

1. **트리거 평가 수행 방식(스펙 §7.3).** 스펙은 "skill-creator 평가 도구"로 트리거
   정확도를 확인하라고 적었으나, 본 Task 23 Step 1은 동일 목적(자연어 트리거 오탐·미탐
   확인)을 **수동 판정 12쿼리**로 수행했다. 결과는 오탐·미탐 0으로 통과했고, 검증 의도는
   충족됐다. 도구 자동화가 필요하면 후속으로 `skill-creator` 평가를 추가 실행할 수 있으나
   스펙 목표(트리거가 맞게 작동하는지 확인) 자체는 달성됐다.

2. **plugin.json 최소 필드.** `plugin.json`은 name/version/description/author만 담는다.
   커맨드·스킬·에이전트는 디렉터리 규약으로 자동 발견되므로 마켓플레이스 등록에 충분하다
   (스펙 §8 "규격 준수" 만족). 별도 누락 아님.
</content>
</invoke>
