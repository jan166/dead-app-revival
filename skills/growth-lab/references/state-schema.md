# 상태 스키마 (단일 소스)

growth-lab의 모든 커맨드(`start`/`implement`/`console`/`daily`/`review`)와
`campaign-analyst` 서브에이전트는 이 문서를 상태 파일의 유일한 기준으로 참조한다.
필드명·값·구조는 이 문서와 한 글자도 다르면 안 된다 — 다른 문서에서 스키마를
재정의하지 말고 이 문서를 링크한다.

상태는 **사용자 앱 레포 안** `.growth/` 폴더에 저장된다:

```
<사용자 앱 레포>/.growth/
├── challenge.yaml      # 단일 진실 소스 — 트랙·설정·phase·checklist·가정·판단 기록
├── plan.md             # /growth-lab:start가 생성하는 상세 계획서 (광고 소재 포함)
├── logs/
│   ├── d1.md
│   ├── d2.md
│   ├── ...
│   └── d7.md           # /growth-lab:daily가 매일 기록하는 체크인 로그
└── report.md           # /growth-lab:review가 생성하는 최종 회고 리포트
```

---

## 1. challenge.yaml 전체 템플릿

```yaml
track: app | web                   # 트랙: 모바일 앱 vs 웹앱

app:                                # 제품 정보
  name: ...
  description: ...
  store_url: ...                   # [web] store_url 대신 site_url 사용
  # site_url: ...                  # [web 전용]

platform: android | ios            # [app 전용] google-ads 경로 vs meta 경로 결정. web에는 없음

stack: react-native | flutter | swift | kotlin | nextjs | react | ...
                                    # 웹은 자유 기술(사용자가 실제 스택 문자열 입력)

analytics: mixpanel | amplitude    # [web] + ga4 병행(전환 추적용, 기본 포함)

activation:
  event: <이벤트명>                 # 예: workout_unlock_first
  rationale: "..."                 # 왜 이 이벤트인지

budget:
  daily_krw: 10000
  total_krw: 70000

schedule:
  duration_days: 7                 # 인터뷰에서 받은 캠페인 기간(일). start가 기록, console이 end_date 계산에 사용
  start_date: ...                  # YYYY-MM-DD. 캠페인 게시일(console 완료 시 확정)
  end_date: ...                    # YYYY-MM-DD. console이 start_date + (duration_days − 1)로 확정

phase: setup | implementing | console | live | done
                                   # 라우팅 기준 (2절 참조). setup은 파일 생성 전 개념 상태 —
                                   #   디스크에 기록되지 않는다(challenge.yaml 부재 = setup).

checklist:                         # 콘솔 세팅 진행 상황 (트랙별 항목, 3절 참조)
  ...: false

assumptions:                       # 사전 추정 → 실측으로 갱신
  cpi_range: [0.1, 0.5]            # USD. [web]은 cpc_range 사용 (cpi_range 대신)
  # cpc_range: [0.05, 0.3]         # [web 전용]
  activation_rate_range: [0.1, 0.3]

campaign:
  d4_rule:
    threshold: 10                  # 일평균 activation 기준
    metric: daily_activations
  bid_strategy: install_volume | in_app_action
                                    # [web] click_volume | conversion_volume
                                    # D4 분기 결과를 기록하는 필드 (전환 전까지는 install_volume/click_volume)

api:                                # 시크릿 자체는 저장하지 않음 (환경변수 안내, 6절 참조)
  mixpanel_configured: false       # 제품 지표 자동 조회
  meta_configured: false           # [iOS/Meta] 광고 지표 자동 조회
```

### 필드 참고

- `app` 블록은 트랙이 `app`일 때 `store_url`을, `web`일 때 `site_url`을 사용한다. 두 키를 동시에 쓰지 않는다.
- `platform`은 `track: app`일 때만 존재한다. `track: web`인 문서에는 이 필드 자체를 쓰지 않는다.
- `assumptions.cpi_range`는 `track: app` 전용, `assumptions.cpc_range`는 `track: web` 전용이다. 두 키를 동시에 쓰지 않는다.
- `campaign.bid_strategy`의 값 집합도 트랙에 따라 다르다: `track: app`은 `install_volume | in_app_action`, `track: web`은 `click_volume | conversion_volume`.
- `api.meta_configured`는 `platform: ios`(Meta 경로)에서만 의미를 가진다. Android는 Google Ads API 연동을 지원하지 않으므로(스펙 9절 YAGNI) 별도 `google_ads_configured` 필드는 두지 않는다.

---

## 2. phase 전이 표

| 현재 phase | 전이 조건 | 다음 phase |
|---|---|---|
| `setup` | `/growth-lab:start` 완료 (challenge.yaml·plan.md 생성) | `implementing` |
| `implementing` | `/growth-lab:implement` 완료 (SDK·이벤트 로깅 구현 + 동작 확인) | `console` |
| `console` | `checklist`의 모든 항목이 `true` | `live` |
| `live` | 종료일(`schedule.end_date`) 경과 + `/growth-lab:review` 완료 | `done` |

`phase`는 각 커맨드/SKILL.md 라우터가 다음에 실행할 절차를 결정하는 유일한 기준이다.
중간에 세션이 끊겨도 `phase`와 `checklist`만 보면 어디서부터 재개할지 판단할 수 있어야 한다.

---

## 3. checklist 트랙별 정의

`checklist`는 `phase: console` 단계에서 `/growth-lab:console`이 한 항목씩 안내하며 갱신한다.
트랙(및 `app`의 경우 `platform`)에 따라 아래 항목만 사용한다. 다른 트랙/플랫폼의 항목을 섞어 쓰지 않는다.

**app / android**
```yaml
checklist:
  firebase_linked: false             # Firebase ↔ Google Ads 연결
  conversion_imported: false         # activation 이벤트를 전환으로 가져오기
  campaign_created: false            # App campaign(UAC) 생성·게시
  analytics_dashboard_created: false # Mixpanel/Amplitude 퍼널·리텐션 대시보드
```

**app / ios**
```yaml
checklist:
  fb_sdk_verified: false             # Facebook SDK App Events 수신 확인
  app_events_visible: false          # 이벤트 관리자에서 activation 이벤트 확인
  campaign_created: false            # Meta 앱 홍보 캠페인 생성·게시
  analytics_dashboard_created: false # Mixpanel/Amplitude 퍼널·리텐션 대시보드
```

**web**
```yaml
checklist:
  ga4_installed: false               # GA4 속성 + gtag 설치 확인
  ads_conversion_linked: false       # GA4 ↔ Google Ads 전환(키 이벤트) 연결
  campaign_created: false            # 검색/PMax 캠페인 생성·게시
  analytics_dashboard_created: false # Mixpanel/Amplitude 퍼널·리텐션 대시보드
```

---

## 4. logs/dN.md 템플릿

`/growth-lab:daily`가 매 일차 실행 후 `.growth/logs/d{N}.md`로 저장한다. N은 1~7.

```markdown
## D{N} ({날짜})

### 입력 지표

​```yaml
# [app] 표준 지표
spend_krw: ...
installs: ...
cpi_usd: ...
activations: ...
activation_rate: ...

# [web] 표준 지표는 아래로 대체
# spend_krw: ...
# clicks: ...
# cpc_usd: ...
# sessions: ...
# activations: ...
# cvr: ...
​```

### 분석

(campaign-analyst의 judgment — 이상 신호, D4 분기 판단, 예산 재보정 등)

### 결정·다음 액션

(오늘 반영한 변경, 사용자에게 안내한 다음 액션)
```

`### 입력 지표` 블록은 반드시 정규화된 YAML이어야 한다(원시 붙여넣기 텍스트가 아니라
`campaign-analyst`가 표준 지표 셋으로 변환한 결과). 값을 알 수 없으면 숫자 대신
`missing`을 쓴다.

---

## 5. report.md 골격

`/growth-lab:review`가 챌린지 종료 후 `.growth/report.md`로 생성한다.

```markdown
# 챌린지 회고 리포트

## 요약

## 퍼널 결과

## 리텐션

## 배운 것

## 제품 개선 백로그

## 다음 사이클 견적
```

각 섹션의 상세 작성 절차와 예시는 `retention-review.md`를 참조한다. 이 문서는 골격(섹션
구성)만 정의하며, 섹션별 분석 방법론은 여기서 다루지 않는다.

---

## 6. 시크릿 규칙

- API 키·토큰(`MIXPANEL_SA_USER`, `MIXPANEL_SA_SECRET`, `META_ACCESS_TOKEN` 등)은
  `.growth/` 폴더의 어떤 파일에도 절대 기록하지 않는다. 항상 환경변수 사용을 안내한다.
- `challenge.yaml`의 `api.mixpanel_configured`/`api.meta_configured`는 연동 여부를
  나타내는 불리언일 뿐, 시크릿 값 자체를 담지 않는다.
- `.growth/`를 레포의 `.gitignore`에 포함할지는 `/growth-lab:start`에서 사용자가
  직접 선택한다(공개 레포일 수 있으므로). 이 문서는 그 선택 로직을 정의하지 않는다 —
  `commands/start.md`가 단일 소스다.
