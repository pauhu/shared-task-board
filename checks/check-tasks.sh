#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a task listed twice, a task with no holder, or a task with a bad version or status.
f=tasks.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' '
/^#/ || /^[[:space:]]*$/ { next }
!h { h = 1; for (i = 1; i <= NF; i++) c[$i] = i; next }
{
  id = $(c["task_id"])
  if (id == "" || (id in seen)) { printf "FAIL: line %d has a blank or repeated task_id\n", NR; exit 1 }
  seen[id] = 1
  if ($(c["holder"]) == "") { printf "FAIL: task %s has no holder\n", id; exit 1 }
  if ($(c["version"]) !~ /^[0-9]+$/) { printf "FAIL: task %s has a version that is not a whole number\n", id; exit 1 }
  if ($(c["status"]) !~ /^(open|held|released|done)$/) { printf "FAIL: task %s has an unknown status\n", id; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
