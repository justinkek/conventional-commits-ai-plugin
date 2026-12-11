#!/usr/bin/env bash

REPOSITORY="$(cd "$(dirname "$0")/.." && pwd)"
BUILT="${CONVENTIONAL_COMMITS_AI_PLUGIN_BUILT:-$REPOSITORY/distributions}"
GUARD="$BUILT/claude/hooks/guard-commit-messages.sh"
RULES="$BUILT/claude/rules/conventional-commits.md"

pass=0
fail=0

verdict() {
  jq --null-input --arg command "$1" \
    '{tool_name:"Bash",tool_input:{command:$command}}' | bash "$GUARD"
}

assert_refuses() {
  if verdict "$2" | grep --quiet --fixed-strings '"deny"'; then
    printf "  OK  %s\n" "$1"
    pass=$((pass + 1))
  else
    printf "  KO  %s — the guard let it through\n" "$1"
    fail=$((fail + 1))
  fi
}

assert_allows() {
  if verdict "$2" | grep --quiet --fixed-strings '"deny"'; then
    printf "  KO  %s — the guard refused it\n" "$1"
    fail=$((fail + 1))
  else
    printf "  OK  %s\n" "$1"
    pass=$((pass + 1))
  fi
}

printf "Test group: a subject in the convention passes\n"

assert_allows "a scope" 'git commit -m "feat(api): add the login page"'
assert_allows "no scope" 'git commit -m "fix: stop the header wrapping"'
assert_allows "a breaking change" 'git commit -m "feat(api)!: drop the v1 endpoint"'
assert_allows "a message in single quotes" "git commit -m 'chore: update the lockfile'"
assert_allows "a body after the subject" 'git commit -m "docs: say where the rules live

The pointer was in two files." '

printf "\nTest group: a command writing no subject is left alone\n"

assert_allows "a commit that opens an editor" "git commit"
assert_allows "a command that is not a commit" "git status"

printf "\nTest group: the type\n"

assert_refuses "no type at all" 'git commit -m "Added the login page."'
assert_refuses "a type outside the list" 'git commit -m "wip: something"'
assert_refuses "a type with no description" 'git commit -m "feat: "'

printf "\nTest group: the description\n"

assert_refuses "a capital letter" 'git commit -m "feat: Add the login page"'
assert_refuses "a full stop" 'git commit -m "feat: add the login page."'
assert_refuses "a subject past the ceiling" \
  "git commit -m \"feat(api): $(printf 'a%.0s' $(seq 1 80))\""

printf "\nTest group: a project can allow more\n"

if CONVENTIONAL_COMMITS_AI_PLUGIN_EXTRA_TYPES=wip verdict 'git commit -m "wip: something"' |
  grep --quiet --fixed-strings '"deny"'; then
  printf "  KO  a type the project added is allowed — it was still refused\n"
  fail=$((fail + 1))
else
  printf "  OK  a type the project added is allowed\n"
  pass=$((pass + 1))
fi

if CONVENTIONAL_COMMITS_AI_PLUGIN_SUBJECT_CEILING=20 verdict 'git commit -m "feat: add the login page"' |
  grep --quiet --fixed-strings '"deny"'; then
  printf "  OK  a ceiling the project lowered is held to\n"
  pass=$((pass + 1))
else
  printf "  KO  a ceiling the project lowered is held to — it was allowed\n"
  fail=$((fail + 1))
fi

printf "\nTest group: the guard states none of the rules itself\n"

if grep --quiet --fixed-strings -e '/conventional-commits.md states' "$GUARD"; then
  printf "  OK  the guard points a refusal back at the rules\n"
  pass=$((pass + 1))
else
  printf "  KO  the guard points a refusal back at the rules\n"
  fail=$((fail + 1))
fi

if grep --quiet --fixed-strings -e '`refactor`' "$RULES"; then
  printf "  OK  the rules list the types\n"
  pass=$((pass + 1))
else
  printf "  KO  the rules list the types\n"
  fail=$((fail + 1))
fi

printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]
