#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a task listed twice, a task with no holder, a status not in the states named in METHOD.md, a missing lease_expires column, or a claimed or active task whose lease expiry is not an ISO UTC time.
f=tasks.tsv
m=METHOD.md
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
[ -f "$m" ] || { echo "FAIL: $m is missing"; exit 1; }
states=$(sed -n 's/^Task states: //p' "$m" | sed -n 1p)
[ -n "$states" ] || { echo "FAIL: $m names no Task states line"; exit 1; }
awk -F'\t' -v states="$states" '
BEGIN { st = states; gsub(/[ \t]/, "", st); n = split(st, a, ","); for (i = 1; i <= n; i++) allowed[a[i]] = 1 }
/^#/ || /^[[:space:]]*$/ { next }
!h {
  h = 1; for (i = 1; i <= NF; i++) c[$i] = i
  nc = split("task_id holder version status lease_expires", req, " ")
  for (k = 1; k <= nc; k++) if (!(req[k] in c)) { printf "FAIL: %s has no %s column\n", FILENAME, req[k]; exit 1 }
  next
}
{
  id = $(c["task_id"])
  if (id == "" || (id in seen)) { printf "FAIL: line %d has a blank or repeated task_id\n", NR; exit 1 }
  seen[id] = 1
  if ($(c["holder"]) == "") { printf "FAIL: task %s has no holder\n", id; exit 1 }
  if ($(c["version"]) !~ /^[0-9]+$/) { printf "FAIL: task %s has a version that is not a whole number\n", id; exit 1 }
  s = $(c["status"])
  if (!(s in allowed)) { printf "FAIL: task %s has status %s, which METHOD.md does not list\n", id, s; exit 1 }
  if (s == "claimed" || s == "active") {
    if ($(c["lease_expires"]) !~ /^[0-9][0-9][0-9][0-9]-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])T([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]Z$/) { printf "FAIL: task %s is %s with no ISO UTC lease_expires\n", id, s; exit 1 }
  }
}' "$f" || exit 1
echo "PASS: $f"
