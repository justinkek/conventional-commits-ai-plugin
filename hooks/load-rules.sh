#!/usr/bin/env bash

payload="$(cat)"

. "$(dirname "$0")/lib/settings.sh"
. "$(dirname "$0")/lib/say.sh"

folder="$(plugin_folder rules)"
rules="$folder/conventional-commits.md"
[ -f "$rules" ] || exit 0

rules_filtered "$rules" \
  | sed "s/{ceiling}/$(setting_value SUBJECT_CEILING)/g" \
  | hook_say "$(hook_event_of "$payload")"
