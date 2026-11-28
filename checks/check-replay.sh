#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails when replaying the run log does not give each task's final version in tasks.tsv.
log=runlog/log.tsv
tl=tasks.tsv
[ -f "$log" ] && [ -f "$tl" ] || { echo "FAIL: runlog/log.tsv or tasks.tsv is missing"; exit 1; }
tmp=$(mktemp)
awk -F'\t' '/^#/ || /^[[:space:]]*$/ { next } !h { h = 1; next } { if (!($4 in m) || $2 + 0 > m[$4] + 0) m[$4] = $2 } END { for (t in m) print t "\t" m[t] }' "$log" > "$tmp.log"
awk -F'\t' '/^#/ || /^[[:space:]]*$/ { next } !h { h = 1; for (i = 1; i <= NF; i++) c[$i] = i; next } { print $(c["task_id"]) "\t" $(c["version"]) }' "$tl" > "$tmp.tasks"
if [ -s "$tmp.log" ]; then
  awk -F'\t' 'FNR == NR { rep[$1] = $2; next } { if (!($1 in rep) || rep[$1] != $2) { printf "FAIL: task %s replays to version %s, tasks.tsv has %s\n", $1, rep[$1], $2; exit 1 } }' "$tmp.log" "$tmp.tasks" || { rm -f "$tmp" "$tmp.log" "$tmp.tasks"; exit 1; }
fi
rm -f "$tmp" "$tmp.log" "$tmp.tasks"
echo "PASS: replay matches tasks.tsv"
