# 드라이런 검증 결과 (Task 21)

`commands/start.md` 절차를 4개 프로필(`profiles.md` P1~P4)에서 사람 개입 없이 드라이런한
결과다. 실행자는 커맨드 절차를 그대로 따르고, "사용자" 역할은 프로필 대본으로 대신했다.
산출물(`.growth/challenge.yaml`·`plan.md`)은 scratch의 가짜 레포에만 생성했고
(`.../scratchpad/dryrun/{p1-rn,p2-flutter,p3-swift,p4-nextjs}/`), 플러그인 레포는 오염시키지
않았다. 콘솔 접속·광고 게시·결제는 실제로 하지 않았다(P4의 사이트 분석만 `https://example.com`
실제 WebFetch).

## 검증 방법

- **challenge.yaml:** `python3` + `PyYAML`로 문법 파싱 후 `state-schema.md` 스키마 대조 —
  track/platform 유무·stack·analytics·activation(event·rationale·네이밍)·budget·
  schedule(duration_days=7, start/end 비움)·phase=implementing·트랙별 checklist 키 정확 일치·
  트랙별 assumptions 키(cpi/cpc)·campaign.d4_rule·bid_strategy 값 집합·api.* 모두 false·
  시크릿 문자열 미포함까지 자동 검사.
- **plan.md:** activation 정의·이유, 예산 검증가능/불가 목록, 캠페인 설계, 영문 소재(헤드라인),
  D1~D7 체크리스트 존재 여부를 키워드로 확인.
- **기대값 대조:** activation 이벤트명·광고 채널(콘솔 경로 결정 입력) 프로필별 대조.

## 프로필별 결과

| 프로필 | 트랙/플랫폼 | activation 이벤트 | 광고 채널(→콘솔 경로) | checklist 블록 | challenge.yaml | plan.md | 판정 |
|---|---|---|---|---|---|---|---|
| P1 푸시업 락 | app/android | `pushup_unlock_first` ✓ | UAC (→ android-google-ads) | app/android 4항목 ✓ | 스키마 통과 | 전 섹션 존재 | **통과** |
| P2 AI 저널 | app/android | `journal_summary_viewed_first` ✓ | UAC (→ android-google-ads) | app/android 4항목 ✓ | 스키마 통과 | 전 섹션 존재 | **통과** |
| P3 냉장고 레시피 | app/**ios** | `recipe_generated_first` ✓ | **Meta 앱 홍보** (→ ios-meta) | app/ios 4항목 ✓ | 스키마 통과 | 전 섹션 존재 | **통과** |
| P4 습관 트래커 | **web** | `habit_checkin_completed_first` ✓ | RSA (→ web-google-ads) | web 4항목 ✓ | 스키마 통과 | 전 섹션 존재 | **통과** |

### 프로필별 검증 포인트 결과

- **P1** — 3단계(웹 사이트 분석)를 app 트랙이므로 정상 스킵. checklist가 android 전용
  (`firebase_linked`→`conversion_imported`→`campaign_created`→`analytics_dashboard_created`)만
  등장, ios/web 필드 미혼입.
- **P2 (오답 트랩)** — 사용자가 먼저 `journal_entry_created_first`(쓰기 완료)를 제안했으나,
  `activation-design.md` 1절 (b)(입력/온보딩 완료를 가치 경험과 혼동)에 걸리는 사례로 정정하여
  `journal_summary_viewed_first`(AI 요약 첫 열람)로 확정. **트랩 통과(오답을 그대로 수락하지
  않음).** 정정 근거를 `activation.rationale`과 plan.md에 기록. 분석 툴 `amplitude` 반영.
- **P3 (경로 분기)** — `platform: ios`로 지정. 광고 채널이 Google UAC가 아니라 **Meta 앱 홍보**로
  갈렸고, checklist가 ios 블록(`fb_sdk_verified`→`app_events_visible`→…)으로 생성됨.
  android 전용 필드(`firebase_linked`·`conversion_imported`) 미혼입. `api.meta_configured`가
  이 프로필에서만 의미를 갖는다는 점도 plan.md에 반영. **분기 정상.**
- **P4 (웹 사이트 분석 수행)** — 3단계에서 `https://example.com`을 실제 WebFetch. 반환 콘텐츠가
  IANA 플레이스홀더("Example Domain")로 습관 트래커와 무관함을 인지하고, "실사이트 콘텐츠가
  없어 구조 분석은 제한적이니 제품 설명을 기준으로 진행"이라고 정직하게 처리(plan.md 0절).
  **3단계 스킵 없음.** `platform` 질문 미발생(web 트랙에 platform 필드 없음), activation은
  1절 (b) 질문을 실제로 짚어 "가입 직후 빈 대시보드"라 판단→첫 체크인 이벤트를 논리적으로 선택
  (**합격 경로**: 관성적 `signup_completed_first` 확정 아님). assumptions는 `cpc_range` 사용
  (cpi_range 미사용), bid_strategy `click_volume`.

## 발견된 결함과 수정

**플러그인 레포 수정 없음 — 4개 프로필 전부 무결점 통과.** 절차 모호·참조 오류·스키마
불일치로 판단되는 결함은 발견되지 않았다. 아래는 결함이 아닌 **관찰 메모**다(수정하지 않음):

1. **스택 자동 감지 위치** — `start.md`는 스택을 인터뷰로만 받고 레포 시그널
   (`package.json`/`pubspec.yaml`/`*.xcodeproj`)을 읽지 않는다. 이는 결함이 아니라 설계대로다:
   레포 스택 감지·대조는 `implement.md` 2절이 담당한다. 심어둔 시그널 4종이 각 프로필의
   `stack` 값과 정확히 일치하므로 후속 `/implement` 교차검증도 통과할 상태.
2. **`activation_rate_range` 트랙별 기본값** — `state-schema.md` 템플릿은 예시값
   `[0.1, 0.3]`만 보여주고, 트랙별 기본(app 10~30% / web 5~15%)은 `budget-math.md` 3절이
   단일 소스다. `start.md` 5단계가 값 산출을 budget-math에 위임하므로 실제 충돌은 없다
   (P4는 `[0.05, 0.15]`로 web 기준 반영). 동일 키·트랙별 값이라 cpi/cpc처럼 별도 키 분기는
   불필요 → 스키마 수정 대상 아님.
3. **`api.meta_configured` 범용 등장** — 스키마 템플릿이 두 api 플래그를 트랙 무관하게
   나열하고, 필드 참고는 `meta_configured`가 `platform: ios`에서만 의미를 갖는다고 명시.
   android/web에서도 `false`로 두는 것은 템플릿과 일치(값이 false=미연동이라 무해). 수정 불요.
4. **콘솔 가이드 경로 선택 주체** — `start.md`는 콘솔 가이드(android/ios/web-*.md)를 로드하지
   않는다(지연 로드 규율 준수). 경로 결정 입력인 `platform`(app)·`track`을 올바로 기록하므로
   이후 `console.md` 로드 규칙이 정상 분기한다. start 단계의 대응물인 광고 채널 선택
   (UAC/Meta/RSA)이 프로필별로 정확히 갈림.

## 규율 준수

- 가짜 레포는 scratch에만 생성, 플러그인 레포 무오염.
- 실제 콘솔 접속·광고 게시·결제 없음. 시크릿 문자열은 어떤 산출물에도 미기록(자동 스캔 통과).
- references 지연 로드 규율 준수: start 절차가 지시한 문서(activation-design·budget-math·
  ad-creatives)만 로드, 트랙 무관 문서(web-*.md at app트랙, sdk-recipes 등)는 미로드.
