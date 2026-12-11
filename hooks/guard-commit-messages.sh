#!/usr/bin/env bash

payload="$(cat)"

. "$(dirname "$0")/lib/tool.sh"
. "$(dirname "$0")/lib/permission.sh"

types="feat fix perf refactor style chore docs test build ci revert"
extra="$(setting_value EXTRA_TYPES)"
[ -n "$extra" ] && types="$types $(printf '%s' "$extra" | tr ':' ' ')"

ceiling="$(setting_value SUBJECT_CEILING)"
case "$ceiling" in
'' | *[!0-9]*) ceiling=72 ;;
esac

refusals=""
refuse() {
  refusals="${refusals}
  - ${1}
    ${2}"
}

# The subject a git commit command would write. A commit with no -m writes its
# message in an editor, which reaches no hook, so nothing is checked there.
subjects_in() {
  printf '%s' "$1" | awk 'BEGIN { RS = "\0" }
    {
      rest = $0
      while (match(rest, /-m[ ]+("[^"]*"|'"'"'[^'"'"']*'"'"'|[^ ]+)/)) {
        value = substr(rest, RSTART, RLENGTH)
        sub(/^-m[ ]+/, "", value)
        gsub(/^["'"'"']|["'"'"']$/, "", value)
        print value
        rest = substr(rest, RSTART + RLENGTH)
      }
    }' | head -n 1
}

typed() {
  local type
  for type in $types; do [ "$1" = "$type" ] && return 0; done
  return 1
}

checked() {
  local subject="$1" head type description
  head="$(printf '%s' "$subject" | head -n 1)"
  [ -n "$head" ] || return 0

  case "$head" in
  *": "*) ;;
  *)
    refuse "$head" "carries no type, and a subject is <type>(<scope>): <description>"
    return 0
    ;;
  esac

  type="${head%%:*}"
  description="${head#*: }"
  type="${type%!}"
  case "$type" in
  *"("*")") type="${type%%(*}" ;;
  esac

  typed "$type" ||
    refuse "$head" "opens on '${type}', and the types are: $(printf '%s' "$types" | tr ' ' ',' | sed 's/,/, /g')"

  [ "${#head}" -le "$ceiling" ] ||
    refuse "$head" "runs to ${#head} characters, past the ceiling of ${ceiling}"

  case "$description" in
  [A-Z]*) refuse "$head" "opens its description with a capital letter" ;;
  esac

  case "$description" in
  *.) refuse "$head" "ends on a full stop" ;;
  esac

  [ -n "$description" ] || refuse "$head" "carries a type and no description"
}

while IFS= read -r entry; do
  [ -n "$entry" ] || continue
  command="$(jq --raw-output '.command // empty' <<< "$entry")"
  [ -n "$command" ] || continue
  checked "$(subjects_in "$command")"
done <<EOF
$(tool_entries "$payload")
EOF

[ -n "$refusals" ] || exit 0

hook_permission deny "This commit message breaks a rule $(plugin_folder rules)/conventional-commits.md states:${refusals}

Read that file, write the message again, and commit once more."
exit 0
