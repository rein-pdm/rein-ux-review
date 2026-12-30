#!/bin/sh
# Walks both reviews offline with rein step. Only a review with every fact
# true may end clean ("Set found to -.").
cd "${WALKS_ROOT:-$(dirname "$0")/..}" || exit 1
fail=0
NONE='{"failure_kind":"none","command":"-","error_text":"-","run_code":"-"}'
BAD='{"failure_kind":"command_failed","command":"gh pr view","error_text":"BOOM","run_code":"r1"}'
PR='task_flow states feedback language access destructive consistent info_load'
TICKET='user_task states feedback language access destructive design_ref testable info_load'

# facts <all facts> <the false fact, or -> <details> [read]: the JSON struct.
# Only the pull request struct holds the result of its own read.
facts() {
  json=
  for f in $1; do
    [ "$f" = "$2" ] && v=false || v=true
    json="$json\"$f\":$v,"
  done
  read_part=${4:-$NONE}
  [ "$1" = "$PR" ] && json="$json$(printf '%s' "$read_part" | tr -d '{}'),"
  printf '{%s"details":"%s"}' "$json" "$3"
}
# walk <name> <text the end must hold> <answer>...
walk() {
  name=$1 text=$2; shift 2
  out=$(rein step main.rein --json --input target=T "$@" 2>&1)
  if printf '%s' "$out" | jq -e --arg t "$text" '.kind == "done" and
    (.instruction | gsub("\\s+"; " ") | contains($t))' >/dev/null 2>&1
  then echo "ok: $name"
  else echo "FAIL: $name"; echo "$out"; fail=1; fi
}
# paths <pr|ticket> <key of the facts> <all facts> [key of the failed read]
paths() {
  kind=$1 key=$2 all=$3 read=$4
  scope="main.scope={\"kind\":\"$kind\",\"has_ux\":true}"
  walk "$kind: failed read in main" 'not checked: we could not read T.' \
    --answer "$scope" --answer "main.failed=$BAD"
  walk "$kind: failed read in the review" 'not checked: we could not read T.' \
    --answer "$scope" --answer "main.failed=$NONE" \
    --answer "$key=$(facts "$all" - - "$BAD")" ${read:+--answer "$read=$BAD"}
  walk "$kind: every fact true is clean" 'Set found to -.' \
    --answer "$scope" --answer "main.failed=$NONE" \
    --answer "$key=$(facts "$all" - -)" ${read:+--answer "$read=$NONE"}
  for fact in $all; do
    walk "$kind: $fact false is a finding" "Failed facts: DETAIL-$fact" \
      --answer "$scope" --answer "main.failed=$NONE" \
      --answer "$key=$(facts "$all" "$fact" "DETAIL-$fact")" \
      ${read:+--answer "$read=$NONE"}
  done
  walk "$kind: a false fact with no detail" 'a UX fact failed with no detail' \
    --answer "$scope" --answer "main.failed=$NONE" \
    --answer "$key=$(facts "$all" info_load -)" ${read:+--answer "$read=$NONE"}
}

paths pr review_pr.ux "$PR"
paths ticket review_ticket.spec "$TICKET" review_ticket.failed
exit $fail
