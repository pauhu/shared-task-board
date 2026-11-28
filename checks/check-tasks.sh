#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a task listed twice, a task with no holder, a status not in the states named in METHOD.md, a missing lease_expires column, a claimed or active task whose lease expiry is not a real UTC time or is already in the past, and a runlog row with a bad time, version, event or unknown task. A header-only tasks.tsv prints SKIP. Limit: state transitions are not replayed; the check sees only the current status.
f=tasks.tsv
m=METHOD.md
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
[ -f "$m" ] || { echo "FAIL: $m is missing"; exit 1; }
states=$(sed -n 's/^Task states: //p' "$m" | sed -n 1p)
[ -n "$states" ] || { echo "FAIL: $m names no Task states line"; exit 1; }
NOW=$(date -u +%Y-%m-%dT%H:%M:%SZ)
awk -F'\t' -v states="$states" -v now="$NOW" '
function leap(y) { return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 }
function real(t,  y, m, d, dm) { y = substr(t,1,4)+0; m = substr(t,6,2)+0; d = substr(t,9,2)+0; dm = 31; if (m == 4 || m == 6 || m == 9 || m == 11) dm = 30; if (m == 2) dm = leap(y) ? 29 : 28; return d >= 1 && d <= dm }
BEGIN { st = states; gsub(/[ \t]/, "", st); n = split(st, a, ","); for (i = 1; i <= n; i++) allowed[a[i]] = 1 }
/^#/ || /^[[:space:]]*$/ { next }
!h {
  h = 1; for (i = 1; i <= NF; i++) c[$i] = i
  nc = split("task_id holder version status lease_expires", req, " ")
  for (k = 1; k <= nc; k++) if (!(req[k] in c)) { printf "FAIL: %s has no %s column\n", FILENAME, req[k]; bad = 1; exit 1 }
  next
}
{
  id = $(c["task_id"])
  if (id == "" || (id in seen)) { printf "FAIL: line %d has a blank or repeated task_id\n", NR; bad = 1; exit 1 }
  seen[id] = 1
  if ($(c["holder"]) == "") { printf "FAIL: task %s has no holder\n", id; bad = 1; exit 1 }
  if ($(c["version"]) !~ /^[0-9]+$/) { printf "FAIL: task %s has a version that is not a whole number\n", id; bad = 1; exit 1 }
  s = $(c["status"])
  if (!(s in allowed)) { printf "FAIL: task %s has status %s, which METHOD.md does not list\n", id, s; bad = 1; exit 1 }
  if (s == "claimed" || s == "active") {
    le = $(c["lease_expires"])
    if (le !~ /^[0-9][0-9][0-9][0-9]-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])T([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]Z$/ || !real(le)) { printf "FAIL: task %s is %s with no real ISO UTC lease_expires\n", id, s; bad = 1; exit 1 }
    if (le < now) { printf "FAIL: task %s is %s but its lease expired at %s (METHOD.md: show it as released)\n", id, s, le; bad = 1; exit 1 }
  }
  rows++
}
END { if (!rows && !bad) print "EMPTY" }' "$f" > .tasks.out || { cat .tasks.out; rm -f .tasks.out; exit 1; }
if grep -q EMPTY .tasks.out; then rm -f .tasks.out; echo "SKIP: $f has no task yet (empty template)"; exit 0; fi
rm -f .tasks.out
if [ -f runlog/log.tsv ]; then
  ids=$(awk -F'\t' '/^#/ || /^[[:space:]]*$/ { next } !h { h = 1; next } { print $1 }' "$f")
  awk -F'\t' -v now="$NOW" -v ids="$ids" 'function leap(y) { return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 }
  function real(t,  y, m, d, dm) { y = substr(t,1,4)+0; m = substr(t,6,2)+0; d = substr(t,9,2)+0; dm = 31; if (m == 4 || m == 6 || m == 9 || m == 11) dm = 30; if (m == 2) dm = leap(y) ? 29 : 28; return d >= 1 && d <= dm }
  BEGIN { n = split(ids, a, "\n"); for (i = 1; i <= n; i++) known[a[i]] = 1 }
  /^#/ || /^[[:space:]]*$/ { next }
  !h { h = 1; next }
  { if ($1 !~ /^[0-9][0-9][0-9][0-9]-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])T([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]Z$/ || !real($1)) { printf "FAIL: runlog/log.tsv line %d has no real UTC time\n", NR; exit 1 }
    if ($2 !~ /^[0-9]+$/) { printf "FAIL: runlog/log.tsv line %d has a version that is not a whole number\n", NR; exit 1 }
    if ($3 !~ /^(claim|write|handoff|release|review)$/) { printf "FAIL: runlog/log.tsv line %d has an event that is not claim, write, handoff, release or review\n", NR; exit 1 }
    if (!($4 in known)) { printf "FAIL: runlog/log.tsv line %d names task %s, which tasks.tsv does not list\n", NR, $4; exit 1 } }' runlog/log.tsv || exit 1
fi
echo "PASS: $f (fields, leases and runlog rows; state transitions are not replayed)"
