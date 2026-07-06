#!/usr/bin/env bash
# growth-lab 구조 lint: 필수 파일 존재 + frontmatter 형식 검사
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
required=(
  .claude-plugin/plugin.json
  commands/start.md commands/implement.md commands/console.md
  commands/daily.md commands/review.md
  skills/growth-lab/SKILL.md
  agents/campaign-analyst.md
  README.md
)
for f in "${required[@]}"; do
  [[ -f $f ]] || { echo "MISSING: $f"; fail=1; }
done
# frontmatter: 커맨드/스킬/에이전트 md는 '---'로 시작해야 함
for f in commands/*.md skills/growth-lab/SKILL.md agents/*.md; do
  [[ -f $f ]] || continue
  head -1 "$f" | grep -q '^---$' || { echo "NO FRONTMATTER: $f"; fail=1; }
done
python3 -c 'import json;json.load(open(".claude-plugin/plugin.json"))' \
  || { echo "BAD JSON: plugin.json"; fail=1; }
exit $fail
