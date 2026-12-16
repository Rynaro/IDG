#!/usr/bin/env bats
# The installed receiver is a prompt. Exercise its shipped constraints and templates.

setup() {
  cd "$BATS_TEST_DIRNAME/.."
}

@test "orran retains IDG and its declared skill set" {
  jq -e '.name == "orran" and .methodology == "IDG"' manifest.json
  grep -Fx 'name: orran' PERSONA.md
  grep -Fx 'methodology: IDG' PERSONA.md
  for skill in $(jq -r '.skills | keys[]' manifest.json); do
    grep -Fx "name: orran-$skill" "skills/$skill/SKILL.md"
    grep -F 'methodology: IDG' "skills/$skill/SKILL.md"
  done
}

@test "each sender profile accepts the previous and current IDs only" {
  jq -e '[.. | objects | .eidolon? | select(.) | .enum] == [["nashu","vigil"]]' schemas/root-cause-report-profile.v2.json
  jq -e '[.. | objects | .eidolon? | select(.) | .const] == ["vigil"]' schemas/root-cause-report-profile.v1.json
}

@test "Orran stays a terminal receiver" {
  grep -Fx '  emits: []' PERSONA.md
  grep -Fx '  downstream: []' PERSONA.md
  grep -F 'name: orran' evals/fixtures/.claude/agents/orran.md
}
