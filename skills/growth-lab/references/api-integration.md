# 선택 API 연동 가이드 (Mixpanel + Meta)

> 최종 검증: 2026-07 — 콘솔 화면·API 버전이 다르면 메뉴 이름으로 검색하고, 에이전트는 웹 검색으로 최신 UI·엔드포인트를 보완할 것.

`/growth-lab:daily`의 기본 데이터 입력은 **화면 값 붙여넣기**다. 이 문서는 그게 귀찮은
사용자를 위한 **선택** 단계다 — 여기서 토큰을 한 번 세팅해 두면 에이전트가 매일 지표를
직접 조회한다. **연동은 필수가 아니다.** 안 해도 붙여넣기로 챌린지 전체를 돌릴 수 있으니,
번거로우면 건너뛰어도 된다.

연동 대상은 두 가지다.

- **Mixpanel Query API** — **모든 트랙 공통.** 제품 지표(activation 이벤트의 일별 카운트).
- **Meta Marketing API** — **`platform: ios` 트랙 전용.** 광고 지표(지출·노출·클릭·설치).
  Android(Google Ads)·web(Google Ads)은 **연동 미지원**이다(사유는 5절).

**역할 분담 — 이 문서에서 중복 서술하지 않는 것:**
- 시크릿(토큰) 취급 규칙과 환경변수명은 `state-schema.md` 6절이 단일 소스다. 이 문서는 그
  규칙을 **적용만** 하고 재정의하지 않는다.
- Meta 개발자 앱 생성·iOS 플랫폼 추가는 `ios-meta.md` 1절. 이 문서는 그 앱을 **재사용**한다.
- 지표를 받은 뒤의 판단(D4 분기·이상 신호)은 `daily-ops.md`, 스키마 필드는 `state-schema.md`.

---

## 0. 공통 시크릿 규칙 (요약 — 단일 소스는 `state-schema.md` 6절)

`state-schema.md` 6절이 정한 규칙을 그대로 따른다. 핵심만 옮기면:

- 토큰·시크릿은 **환경변수로만** 둔다. `.growth/` 폴더의 어떤 파일에도, 레포의 어떤 파일에도
  절대 기록하지 않는다.
- `challenge.yaml`의 `api.*` 필드는 연동 여부를 나타내는 **불리언일 뿐**, 시크릿 값 자체를
  담지 않는다.
- **에이전트는 토큰 값을 화면에 출력하지 않는다.** curl을 실행할 때도 `$MIXPANEL_SA_SECRET`
  처럼 **환경변수 참조 형태로만** 다루고, 값을 풀어서 로그·응답에 노출하지 않는다.

아래 curl 예시의 환경변수명(`MIXPANEL_SA_USER`, `MIXPANEL_SA_SECRET`, `META_ACCESS_TOKEN`)은
`state-schema.md` 6절과 정확히 일치한다.

---

## 1. Mixpanel Query API (모든 트랙, 제품 지표)

제품 안에서 직접 찍는 activation 이벤트의 **일별 카운트**를 가져온다. 광고 어트리뷰션과
무관하게 "그 행동이 실제로 몇 번 일어났는가"를 그대로 세므로, 저예산 챌린지의 **제품 판단
지표**로 가장 신뢰할 만하다(iOS 광고 콘솔 숫자보다 우선하는 이유는 `ios-meta.md` 3절).

### 1-1. 서비스 계정 만들기

사람 계정 비밀번호 대신 **서비스 계정**(스크립트용 계정)을 쓴다.

1. Mixpanel 로그인 → 좌하단 톱니 또는 조직명 → **Organization Settings(조직 설정)** →
   **Service Accounts(서비스 계정)**.
2. **+ Add Service Account** → 이름 입력 → **역할(Role)은 읽기 권한**(Analyst 또는 그 이하)이면
   충분하다(조회만 하므로 쓰기 권한 불필요) → 조회할 **프로젝트를 선택**.
3. 생성 직후 화면에 **Username**과 **Secret**이 뜬다. **Secret은 이때 한 번만 보이므로**
   바로 복사한다(놓치면 계정을 다시 만든다). 이 값이 각각 `MIXPANEL_SA_USER` /
   `MIXPANEL_SA_SECRET`이다.

### 1-2. project_id 확인

서비스 계정 인증에는 **project_id**가 필수다.

- 톱니 → **Project Settings(프로젝트 설정)** 상단에 **Project ID**(정수)가 표시된다.
- 또는 Mixpanel을 열었을 때 브라우저 주소창 URL의 `project_id=` 값을 봐도 된다.

### 1-3. 환경변수 세팅 (`~/.zshrc` 예시)

셸 설정 파일에 넣어 두면 매번 입력할 필요가 없다. `~/.zshrc`에 아래를 추가하고
`source ~/.zshrc`(또는 터미널 재시작):

```bash
export MIXPANEL_SA_USER="여기에_서비스계정_username"
export MIXPANEL_SA_SECRET="여기에_서비스계정_secret"
```

> 실제 값 형태는 문서에 남기지 않는다. 위 두 줄은 **본인 로컬 `~/.zshrc`에만** 넣고,
> 레포·`.growth/`에는 절대 커밋하지 않는다(0절).

### 1-4. activation 이벤트 일별 카운트 조회 (curl)

`challenge.yaml`의 `activation.event` 값을 이벤트명으로, 챌린지 기간을 날짜 범위로 넣는다.
아래는 셸 변수(`PID`·`ACTIVATION_EVENT`·`FROM`·`TO`)로 채운 예시다:

```bash
curl -s "https://mixpanel.com/api/query/segmentation?project_id=$PID&event=${ACTIVATION_EVENT}&from_date=$FROM&to_date=$TO&unit=day" \
  -u "$MIXPANEL_SA_USER:$MIXPANEL_SA_SECRET"
```

- 인증은 **HTTP Basic Auth**(`-u "user:secret"`)로, 서비스 계정 username/secret을 그대로 쓴다.
- `from_date`·`to_date`는 `yyyy-mm-dd`(양끝 포함), `unit=day`면 하루 단위로 쪼개 준다.
- **데이터 리전 주의:** EU 프로젝트는 `https://eu.mixpanel.com/api/...`, 인도(IN) 프로젝트는
  `https://in.mixpanel.com/api/...`를 써야 한다. 리전이 안 맞으면 인증은 되는데 데이터가 비어
  오거나 에러가 난다. 대부분 US(`mixpanel.com`)지만, EU 리전으로 가입했다면 호스트를 바꾼다.

### 1-5. 응답에서 일별 카운트 읽는 법

응답 JSON은 `data.series`(날짜 목록)와 `data.values[<이벤트명>]`(날짜→카운트 맵) 구조다:

```json
{
  "data": {
    "series": ["2026-07-01", "2026-07-02", "2026-07-03"],
    "values": {
      "workout_unlock_first": {
        "2026-07-01": 12,
        "2026-07-02": 9,
        "2026-07-03": 15
      }
    }
  },
  "legend_size": 1
}
```

특정 날짜의 activation 수는 `data.values["workout_unlock_first"]["2026-07-02"]`처럼 읽는다(위
예시에서 9). 그날치를 `logs/dN.md`의 `activations`에 넣고, 기간 전체 합/추이는 `series`를
순회해 계산한다. 이벤트명이 `values`에 키로 없으면 그 기간에 이벤트가 0건이었거나 이벤트명이
틀린 것이니, `challenge.yaml`의 `activation.event`와 대소문자까지 정확히 맞는지 확인한다.

---

## 2. Meta Marketing API (`platform: ios` 트랙, 광고 지표)

iOS 트랙의 광고 지출·노출·클릭·설치를 가져온다.

### 2-1. 왜 Meta는 되고 Google Ads는 안 되나

Meta Marketing API는 **개발자 토큰 심사 절차가 없다.** 이미 만든 개발자 앱에 시스템 사용자
토큰만 발급하면 바로 조회가 되므로, 1인 개발자도 **약 30분**이면 세팅이 끝난다. 반면
Google Ads API는 별도 **개발자 토큰 심사**를 통과해야 실데이터를 조회할 수 있어(자세한 사유는
5절) 이 챌린지에선 지원하지 않는다.

### 2-2. 시스템 사용자 토큰 발급 (클릭 경로)

**이미 `ios-meta.md` 1절에서 만든 Meta 개발자 앱을 재사용**한다(새 앱을 또 만들 필요 없다).

1. [business.facebook.com/settings](https://business.facebook.com/settings) → 비즈니스 설정.
2. 좌측 **사용자(Users) → 시스템 사용자(System users)** → **추가(Add)**로 시스템 사용자를
   하나 만든다(이름 예: `growth-lab-readonly`, 역할은 일반 시스템 사용자면 충분).
3. 만든 시스템 사용자 선택 → **자산 추가(Add assets) → 광고 계정(Ad accounts)** → 조회할
   **광고 계정을 선택**하고 **`ads_read`(성과 보기)** 권한을 준다(조회만 하므로 관리 권한 불필요).
4. 같은 화면의 **토큰 생성(Generate token)** → 재사용할 **개발자 앱을 선택** → 권한 목록에서
   **`ads_read`**(필요시 `read_insights`도) 체크 → 생성.
   - **토큰 만료:** 이 화면에서 만료를 **"만료 안 함(Never)"**으로 두면 무기한 토큰이 발급된다
     (일반 사용자 토큰이 60일 만에 만료되는 것과 달리, 시스템 사용자 토큰은 무기한 옵션이 있다).
     7일 챌린지엔 무기한이 편하다.
   - 생성된 토큰은 **이때 한 번만** 전체가 보인다 → 바로 복사. 이 값이 `META_ACCESS_TOKEN`이다.
5. **광고 계정 ID(act_) 확인:** 비즈니스 설정 → **계정(Accounts) → 광고 계정(Ad accounts)**
   에서 계정을 고르면 숫자 ID가 보인다. API에선 앞에 `act_`를 붙여 `act_<숫자>` 형태로 쓴다
   (광고 관리자 상단 계정 드롭다운에서도 확인 가능).

환경변수는 1-3절과 같은 방식으로 `~/.zshrc`에 둔다:

```bash
export META_ACCESS_TOKEN="여기에_시스템사용자_토큰"
```

### 2-3. insights 조회 (curl)

`AD_ACCOUNT_ID`에는 `act_` 뒤의 숫자만 넣는다(예시는 v25.0 기준):

```bash
curl -s "https://graph.facebook.com/v25.0/act_${AD_ACCOUNT_ID}/insights?fields=spend,impressions,clicks,actions&date_preset=yesterday&access_token=$META_ACCESS_TOKEN"
```

- **API 버전:** `v25.0`은 2026-07 기준 최신 버전이다(2026-02 릴리스). Meta는 정기적으로
  버전을 올리니(그리고 오래된 버전은 만료된다), 호출이 버전 오류를 내면 Graph API Explorer
  상단에 표시된 **현재 기본 버전**으로 바꾼다.
- `date_preset=yesterday`는 어제 하루치다. 특정 날짜/기간이 필요하면 `date_preset` 대신
  `time_range={'since':'2026-07-01','until':'2026-07-01'}`을 쓴다.

### 2-4. 응답에서 지표 읽는 법 (특히 actions 배열)

`spend`·`impressions`·`clicks`는 최상위 문자열 값으로 온다. 설치·activation 같은 **전환은
`actions` 배열** 안에 `{action_type, value}` 형태로 흩어져 온다:

```json
{
  "data": [
    {
      "spend": "8140.00",
      "impressions": "5200",
      "clicks": "180",
      "actions": [
        { "action_type": "link_click", "value": "180" },
        { "action_type": "mobile_app_install", "value": "22" },
        { "action_type": "app_custom_event.workout_unlock_first", "value": "6" }
      ],
      "date_start": "2026-07-02",
      "date_stop": "2026-07-02"
    }
  ]
}
```

- **설치**: `actions`에서 `action_type`이 **`mobile_app_install`**(집계형은 `omni_app_install`)
  인 항목의 `value`를 읽는다(위 예시 22).
- **커스텀 activation 이벤트**: `action_type`이 **`app_custom_event.<이벤트명>`** 형태로 온다
  (위 예시 `app_custom_event.workout_unlock_first` → 6). 배열을 순회하며 원하는 `action_type`을
  찾아 `value`를 꺼내는 식으로 읽는다.
- **iOS는 이 값이 흐릿하다.** SKAdNetwork/AEM 집계 지연·유실 때문에 광고 콘솔(=이 API)의
  activation은 실제보다 늦고 적게 잡힐 수 있다(`ios-meta.md` 3절). 그래서 **지출·클릭·설치는
  이 API로, activation의 제품 판단은 Mixpanel(1절) 숫자로** 나눠 본다.

---

## 3. 연동 완료 처리 (challenge.yaml 갱신)

각 API의 **테스트 호출이 실제로 데이터를 반환**하면(인증 성공 + 응답 JSON 정상), `.growth/`의
`challenge.yaml`에서 해당 플래그를 `true`로 바꾼다:

```yaml
api:
  mixpanel_configured: true    # 1-4절 curl이 정상 응답한 뒤
  meta_configured: true        # [ios 전용] 2-3절 curl이 정상 응답한 뒤
```

- 이 필드가 `true`가 되면 이후 `/growth-lab:daily`가 붙여넣기를 기다리지 않고 **에이전트가
  직접 위 curl을 호출**해 지표를 채운다.
- 플래그는 **불리언일 뿐**이다 — 토큰 값 자체는 여기 절대 넣지 않는다(0절).
- `meta_configured`는 `platform: ios`에서만 의미가 있다(스키마 근거는 `state-schema.md` 1절
  필드 참고). Android·web은 이 필드를 두지 않는다.
- 테스트 호출이 실패하면(401/권한 오류·빈 데이터) 플래그를 `true`로 올리지 말고, 붙여넣기
  방식으로 그대로 진행한다. 반쪽 연동으로 두면 `/daily`가 빈 값을 받아 오판할 수 있다.

---

## 4. Google Ads API를 지원하지 않는 이유

Android·web 트랙은 광고를 Google Ads로 집행하지만, **Google Ads API 자동 조회는 지원하지
않는다.** 이유는 **개발자 토큰(developer token) 심사** 때문이다.

- Google Ads API로 실제 계정 데이터를 조회하려면 개발자 토큰이 **Basic 이상 액세스**로
  승인돼야 한다. 이 승인은 신청서 제출 + Google의 심사(수일~수주)를 거치며, API 준수 사항
  확인 등 1인 개발자에겐 무거운 진입장벽이다.
- 일 1만원·7일짜리 검증 챌린지에서 이 심사를 기다리는 건 배보다 배꼽이 크다(스펙상 YAGNI).

**대안(연동 없이도 충분하다):**
- **화면 붙여넣기** — `/growth-lab:daily` 기본 방식. Google Ads 대시보드의 그날 지출·클릭·전환
  숫자를 그대로 붙여넣으면 에이전트가 표준 지표로 정규화한다.
- **CSV 내보내기** — Google Ads 리포트를 CSV로 내려받아 그 값을 붙여넣어도 된다.

제품 지표(activation)는 트랙과 무관하게 **Mixpanel 연동(1절)**으로 자동화할 수 있으니, Android·
web도 "제품 지표는 API, 광고 지표는 붙여넣기"로 반쪽만 자동화하는 선택이 가능하다.

---

## 참고 (2026-07 검증 시 확인한 최신 API)

- **Mixpanel Query API** — Segmentation 엔드포인트 `GET https://mixpanel.com/api/query/segmentation`,
  서비스 계정 **HTTP Basic Auth**, `project_id` 필수. 응답은 `data.series` + `data.values[event][date]`.
  리전별 호스트: US `mixpanel.com` / EU `eu.mixpanel.com` / IN `in.mixpanel.com`.
- **Meta Marketing API** — `GET https://graph.facebook.com/v25.0/act_<ID>/insights`, `ads_read`
  권한, 시스템 사용자 토큰(무기한 옵션). v25.0은 2026-02 릴리스로 2026-07 기준 최신. 전환은
  `actions` 배열의 `{action_type, value}`(설치 `mobile_app_install`, 커스텀 `app_custom_event.*`).
- 콘솔 개편·API 버전 상향으로 화면·엔드포인트가 다르면 메뉴 이름/버전으로 검색하거나 최신
  문서를 웹 검색으로 보완할 것.
