# 마케팅 용어 사전

growth-lab 커맨드와 문서에서 쓰는 마케팅·광고 용어를 초보 개발자 기준으로 정리한다.
포맷: `**용어(영문)** — 한 줄 정의. _챌린지 맥락:_ 한 줄`.

---

## 광고비 단위 (Cost Metrics)

**CPI (Cost Per Install)** — 설치 1건당 광고비. _챌린지 맥락:_ 일 1만원에 CPI $0.2면 하루 약 35설치.

**CPA (Cost Per Action)** — 특정 행동(대개 activation) 1건당 광고비. _챌린지 맥락:_ CPI보다 항상 크거나 같다 — 설치한 사람 전부가 activation까지 가지 않기 때문.

**tCPA (target CPA)** — "이 정도 비용까지만 내고 그 행동을 사고 싶다"고 입찰 시스템에 알려주는 목표값. _챌린지 맥락:_ D4 분기에서 `in_app_action`/`conversion_volume` 전략으로 바꿀 때 tCPA를 직접 설정하게 된다.

**CPC (Cost Per Click)** — 클릭 1건당 광고비. _챌린지 맥락:_ 웹 트랙(검색 캠페인)에서는 설치 대신 클릭이 기본 과금 단위다.

**CPM (Cost Per Mille)** — 노출 1,000회당 광고비. _챌린지 맥락:_ 일 1만원 예산에서는 대부분 CPI/CPC 입찰을 쓰므로 CPM은 참고 지표로만 보게 된다.

---

## 성과 비율 (Rate Metrics)

**CTR (Click-Through Rate)** — 노출 대비 클릭 비율. _챌린지 맥락:_ CTR이 낮으면 소재(이미지·카피)가 문제, CVR이 낮으면 랜딩/앱 경험이 문제 — 원인을 나눠서 봐야 한다.

**CVR (Conversion Rate)** — 클릭·설치 대비 전환(activation 등) 비율. _챌린지 맥락:_ `assumptions.activation_rate_range`가 사전 추정한 CVR이고, 매일 로그에서 실측으로 갱신된다.

**ROAS (Return On Ad Spend)** — 광고비 대비 매출. _챌린지 맥락:_ 7일·7만원 챌린지는 수익화 이전 단계라 ROAS를 계산할 매출 자체가 없는 경우가 많다 — activation_rate가 대신 핵심 지표.

---

## 광고 노출 기본 개념

**노출 (Impression)** — 광고가 화면에 한 번 표시된 횟수. _챌린지 맥락:_ 예산이 작을수록 노출 수도 적으니 통계적 노이즈(하루치 데이터로 성급한 결론)를 조심해야 한다.

**도달 (Reach)** — 광고를 본 고유 사용자 수(중복 제외). _챌린지 맥락:_ 노출은 도달보다 항상 크거나 같다 — 같은 사람이 여러 번 볼 수 있어서.

---

## 캠페인 유형

**App campaign (UAC, Universal App Campaign)** — Google Ads가 자동으로 여러 채널(검색·디스플레이·YouTube·Play)에 광고를 뿌리고 최적화하는 앱 설치용 캠페인. _챌린지 맥락:_ Android 트랙의 기본 캠페인 유형 — 소재만 넣으면 나머지는 Google이 자동 배분한다.

**Performance Max** — 구글의 모든 채널(검색·디스플레이·유튜브·지도·지메일 등)을 하나의 캠페인·하나의 입찰 목표로 묶어 자동 최적화하는 캠페인 유형. _챌린지 맥락:_ 웹 트랙에서 검색 캠페인과 함께 고려할 수 있는 옵션 — 단, 자동화 폭이 커서 초반엔 데이터가 적어 최적화가 불안정할 수 있다.

**검색 캠페인 (Search Campaign)** — 사용자가 특정 키워드로 검색했을 때 노출되는 텍스트 광고. _챌린지 맥락:_ 웹 트랙의 기본 캠페인 유형 — 클릭당 과금(CPC)이 기본.

---

## 입찰·측정

**입찰 전략 (Bid Strategy)** — 광고 시스템에 "무엇을 최적화할지" 알려주는 설정값. _챌린지 맥락:_ `challenge.yaml`의 `campaign.bid_strategy`가 이 값을 기록한다 — 초반은 `install_volume`/`click_volume`(양 확보), D4 이후 데이터가 쌓이면 `in_app_action`/`conversion_volume`(activation 최적화)로 전환.

**어트리뷰션 (Attribution)** — 전환(설치·activation)이 어떤 광고·채널 덕분에 일어났는지 연결하는 과정. _챌린지 맥락:_ SDK(Mixpanel/Amplitude)와 광고 플랫폼(Google Ads/Meta)을 연동해야 "이 activation이 이 캠페인에서 왔다"고 자동 판정된다.

**전환 창 (Conversion Window)** — 광고 클릭·노출 후 며칠 이내의 행동까지 그 광고의 성과로 인정할지 정하는 기간. _챌린지 맥락:_ 7일 챌린지는 짧으므로 전환 창을 너무 길게(예: 30일) 잡으면 챌린지 종료 후 데이터가 뒤늦게 들어와 분석이 흔들릴 수 있다.

**SKAdNetwork / ATT (iOS)** — 애플의 개인정보 보호 정책(ATT, App Tracking Transparency)과 그로 인해 제한된 환경에서 광고 성과를 집계하는 애플의 자체 어트리뷰션 프레임워크(SKAdNetwork). _챌린지 맥락:_ iOS 트랙(Meta 광고)은 Android보다 개별 사용자 단위 추적이 제한적이라 캠페인 최적화 신호가 늦게, 뭉뚱그려 도착할 수 있다는 점을 감안해야 한다.

---

## 제품 지표

**activation** — 사용자가 제품의 핵심 가치를 처음 경험한 순간. 상세 정의·판별 기준·이벤트 설계는 `activation-design.md` 참조. _챌린지 맥락:_ `challenge.yaml`의 `activation.event`에 기록되는, 이 챌린지 전체가 최적화하려는 단일 목표 행동.

**onboarding funnel** — 설치 직후부터 activation(혹은 그 이전 단계)까지 사용자가 거치는 화면·단계의 순서. _챌린지 맥락:_ activation 이벤트가 안 잡히면 온보딩 퍼널의 어느 단계에서 이탈하는지부터 봐야 한다.

**retention (D1/D7)** — 설치일(D0) 기준 1일 후(D1), 7일 후(D7)에 다시 앱을 켠 사용자 비율. _챌린지 맥락:_ 7일 챌린지 종료 시점엔 D7 리텐션까지는 보기 어렵고, D1 리텐션과 activation률이 1차 판단 근거가 된다 — `report.md`의 "리텐션" 섹션에서 다룬다.

**cohort** — 같은 시점(주로 같은 날 설치)에 유입된 사용자 묶음. 리텐션·activation률을 날짜별로 비교할 때 쓰는 단위. _챌린지 맥락:_ 캠페인 조정 전후 성과를 비교하려면 "D1~D3 설치 cohort" vs "D5~D7 설치 cohort"처럼 나눠 봐야 한다.

**LTV (Lifetime Value)** — 사용자 1명이 서비스 생애 동안 만들어내는 총 가치(매출 등). _챌린지 맥락:_ 7일·7만원 규모에서는 LTV를 신뢰성 있게 추정하기엔 표본이 너무 작다 — 다음 사이클 견적에서나 방향성 정도로 언급.

**MMP (Mobile Measurement Partner)** — 여러 광고 채널의 설치·이벤트를 한곳에서 집계·어트리뷰션하는 제3자 측정 도구(Adjust, AppsFlyer 등). _챌린지 맥락:_ 이 챌린지는 예산·규모상 MMP 없이 Mixpanel/Amplitude + Google Ads/Meta 자체 연동으로 충분하다 — MMP는 캠페인이 여러 채널로 커졌을 때 고려할 다음 단계.
