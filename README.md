# growth-lab

> **버려진 앱, 7만원, 진짜 유저.** — Abandoned app, ₩70,000, real users.

일 1만원 × 7일(총 7만원, 약 $50)의 진짜 광고 예산으로 **실사용자를 획득하고 activation을 검증하는** 7일 챌린지를, 셋업부터 회고까지 동반하는 Claude Code 플러그인입니다. 이미 출시해 둔(그러나 방치된) 앱이나 웹서비스를 교보재 삼아, paid 마케팅과 퍼널 분석을 **실제 돈과 실제 유저로** 배웁니다.

## 이 챌린지로 배우는 것

1. **Paid 마케팅 용어와 유저 확보** — CPI·CPC·CTR·CVR·CPA·ROAS를 개념이 아니라 내 대시보드의 숫자로 읽습니다.
2. **전환 추적 · 캠페인 세팅** — Google Ads/Meta 콘솔에서 전환을 직접 정의하고, 앱/웹에 이벤트를 심어 광고가 진짜 유저 행동까지 이어지는지 연결합니다.
3. **Activation funnel 분석** — 설치/방문 → 온보딩 → activation 퍼널에서 유저가 **어디서 이탈하는지**를 찾습니다.
4. **리텐션 측정** — 획득한 유저가 다음 날 다시 오는지(D1/D7 리텐션)를 재고, 다음 사이클을 숫자로 견적합니다.

## 준비물

- **출시된 영문 UI 앱**(Android 또는 iOS) **또는 영문 웹서비스** 하나. 이미 스토어/웹에 올라가 있어야 합니다(신규 개발은 이 챌린지의 범위가 아닙니다). 영문 UI를 권장하는 이유는 저CPI/저CPC 지역으로 타깃을 넓혀 7만원의 표본을 극대화하기 위해서입니다.
- **Claude Code** 구독 (이 플러그인을 실행할 환경).
- **광고 예산 일 1만원 × 7일 = 7만원.** 본인의 Google Ads / Meta 광고 계정에서 **직접 결제**합니다. 이 플러그인은 결제·게시 버튼을 대신 누르지 않습니다(아래 정책 참조).

## 지원 트랙

| 트랙 | 광고 채널 | 전환 추적 | 분석 툴 |
|---|---|---|---|
| **Android** | Google Ads App campaign (UAC) | Firebase → Google Ads 전환 연결 | Mixpanel / Amplitude |
| **iOS** | Meta 앱 홍보 캠페인 | Facebook SDK App Events | Mixpanel / Amplitude |
| **웹** | Google Ads 검색 · Performance Max | GA4 키 이벤트 → Google Ads 전환 | Mixpanel / Amplitude (+ GA4 병행) |

## 설치

> 아래 명령은 [Claude Code 플러그인 공식 문서](https://code.claude.com/docs/en/plugins)의 절차를 따릅니다. GitHub 공개 전이라 마켓플레이스 주소는 `<repo-url>` 플레이스홀더입니다 — 공개 시 실제 `owner/repo`로 바꿔 쓰세요.

**A. 로컬에서 바로 실행 (개발·체험용)**

레포를 클론한 뒤 `--plugin-dir`로 이 폴더를 가리켜 실행합니다:

```bash
git clone <repo-url> growth-lab
claude --plugin-dir ./growth-lab
```

**B. 마켓플레이스로 설치 (공개 후)**

Claude Code 안에서 이 레포를 마켓플레이스로 추가하고 설치합니다:

```
/plugin marketplace add <owner/repo>
/plugin install growth-lab
```

설치 후 커맨드는 플러그인 네임스페이스가 붙습니다 — 예: `/growth-lab:start`. 변경 사항을 반영하려면 `/reload-plugins`.

## 사용 흐름

챌린지는 5개 커맨드의 여정입니다. **자연어로 불러도** 됩니다("내 앱 광고 한번 돌려보고 싶어", "오늘 캠페인 어때?") — 스킬 라우터가 상태 파일(`.growth/challenge.yaml`)의 `phase`를 읽어 알맞은 단계로 안내합니다.

```
/growth-lab:start  →  :implement  →  :console  →  :daily ×7  →  :review
   (셋업·계획)         (SDK 심기)      (콘솔 세팅)    (D1~D7 운영)    (회고·견적)
```

| 커맨드 | 하는 일 | phase 전이 |
|---|---|---|
| `:start` | 트랙 인터뷰 · activation 정의 · 예산 타당성 · 광고 소재 · 계획서(`.growth/`) 생성 | setup → implementing |
| `:implement` | 분석 SDK 설치·초기화, activation 이벤트를 앱 코드에 직접 로깅 | implementing → console |
| `:console` | 광고·분석 콘솔을 화면 단위로 동반, 트랙별 체크리스트를 한 항목씩 완료 | console → live |
| `:daily` | 매일 지표 수집 → `campaign-analyst`로 분석 → D4 분기·이상 신호 판단 → 로그 기록 | live (D1~D7) |
| `:review` | 퍼널 이탈·리텐션·실측 vs 가정 종합 → `report.md` → 다음 사이클 견적 | live → done |

모든 산출물은 사용자 앱 레포의 `.growth/` 폴더에 남습니다(`challenge.yaml`·`plan.md`·`logs/dN.md`·`report.md`).

## 동작 원리

**진단 → 처방 프레임워크.** activation 신호가 부족할 때 이 에이전트는 소재부터 갈아엎지 않습니다. 원인을 **정해진 순서로** 배제합니다 — ① 트래킹(측정)이 깨졌나 → ② 제품(온보딩)에서 이탈하나 → ③ 광고(소재·타깃)가 약한가 → ④ 아직 표본이 부족한가. 순서가 핵심입니다: 트래킹 버그를 광고 문제로 착각해 소재를 바꾸면 시간과 예산만 낭비되기 때문입니다. 그래서 D1의 최우선 과제는 "activation 이벤트가 실제로 도착하는가" 확인입니다.

**예산 타당성 계산기.** 7만원(약 $50)으로 무엇을 신뢰할 수 있고 무엇은 표본 부족으로 판단을 미뤄야 하는지를 숫자로 잡습니다. 지역별 CPI/CPC 벤치마크로 예상 설치·클릭 수를 추정하고(저CPI 지역일수록 표본이 커짐), 최소 표본 룰로 "이 비율을 믿어도 되는가"를 가르며, 매일 실측으로 가정을 재보정해 "종료 시 총 activation" 페이스를 다시 계산합니다. D4의 입찰 전략 전환(양 모으기 → activation 최적화)도 일평균 10건이라는 이 계산에 근거합니다.

## 정책 · 비용 주의

- **광고비는 본인 계정에서 직접 결제합니다.** 이 플러그인은 안내·분석까지만 하고, **결제·캠페인 게시(Publish) 버튼을 절대 대신 누르지 않습니다.** 최종 실행은 항상 사용자가 합니다.
- **API 키·토큰은 환경변수로만** 다룹니다(`MIXPANEL_SA_SECRET`, `META_ACCESS_TOKEN` 등). `.growth/` 폴더의 어떤 파일에도 시크릿을 기록하지 않습니다.
- **`.growth/`의 gitignore는 선택입니다.** 공개 레포라면 `:start` 단계에서 `.gitignore`에 추가할지 직접 고릅니다.

## 라이선스

MIT
