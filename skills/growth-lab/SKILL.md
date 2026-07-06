---
name: growth-lab
description: 저예산 실사용자 획득 챌린지(광고 캠페인·activation 검증)를 셋업부터 회고까지 동반하는 그로스 에이전트. 사용자가 "내 앱 광고 한번 돌려보고 싶어", "유저 데이터 좀 봐줘", "오늘 캠페인 어때", "activation/퍼널/리텐션 분석해줘", "유저가 어디서 이탈해", "리텐션 어떻게 재", "CPI/CPC가 뭐야", "growth lab" 처럼 앱·웹 유저 획득·paid 마케팅(Google Ads·Meta)·전환/퍼널 분석을 요청할 때 사용. run ads / user acquisition / activation / retention / funnel / campaign 같은 영어 표현도 트리거. 단순 마케팅 카피·SNS 문구 작성 요청(예: "인스타 캡션 써줘")은 이 스킬이 아니다. 신규면 start, 진행 중이면 상태 파일(.growth/challenge.yaml) 기준으로 해당 단계 절차를 실행한다.
---

# growth-lab 라우터

이 스킬은 절차를 직접 기술하지 않는다. 상태를 읽어 **어느 커맨드 파일의 절차를 실행할지** 라우팅만 한다. 절차의 단일 소스는 각 커맨드 파일(`${CLAUDE_PLUGIN_ROOT}/commands/*.md`)이다.

1. 현재 작업 레포에서 `.growth/challenge.yaml`을 찾는다.
2. **없으면** (= `setup`): 챌린지가 무엇인지 한 단락으로 소개한 뒤, `${CLAUDE_PLUGIN_ROOT}/commands/start.md`의 절차를 실행한다.
3. **있으면** `phase` 값으로 라우팅한다 — 해당 커맨드 파일을 열어 그 절차를 그대로 따른다:

| phase | 실행할 절차 |
|---|---|
| (파일 없음 = setup) | `${CLAUDE_PLUGIN_ROOT}/commands/start.md` |
| `implementing` | `${CLAUDE_PLUGIN_ROOT}/commands/implement.md` |
| `console` | `${CLAUDE_PLUGIN_ROOT}/commands/console.md` |
| `live` | `${CLAUDE_PLUGIN_ROOT}/commands/daily.md` (사용자가 회고를 원하면 `${CLAUDE_PLUGIN_ROOT}/commands/review.md`) |
| `done` | `${CLAUDE_PLUGIN_ROOT}/commands/review.md`의 결과를 요약하거나 다음 사이클을 제안 |

4. 용어(CPI·CPC·CVR·activation 등) 질문이면 `${CLAUDE_PLUGIN_ROOT}/skills/growth-lab/references/glossary.md`만 로드해 답한다.
5. 절차·수치·스키마를 이 파일에 중복 기술하지 않는다 — 커맨드 파일과 references가 단일 소스다.
