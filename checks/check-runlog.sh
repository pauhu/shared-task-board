#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a run log line with a bad time, an unknown event, a non-whole version or a blank task id.
f=runlog/log.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' '
/^#/ || /^[[:space:]]*$/ { next }
!h { h = 1; next }
{
  if ($1 !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T/) { printf "FAIL: %s line %d has no UTC time\n", FILENAME, NR; exit 1 }
  if ($2 !~ /^[0-9]+$/) { printf "FAIL: %s line %d has a version that is not whole\n", FILENAME, NR; exit 1 }
  if ($3 !~ /^(claim|write|handoff|release|review)$/) { printf "FAIL: %s line %d has an unknown event\n", FILENAME, NR; exit 1 }
  if ($4 == "") { printf "FAIL: %s line %d has no task id\n", FILENAME, NR; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
