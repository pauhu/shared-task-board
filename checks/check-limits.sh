#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a stop limit that is not a whole number, or a limits file with no question route when limits are set.
f=limits.md
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
r=$(sed -n 's/^Max rounds per task (whole number):[[:space:]]*//p' "$f" | sed -n 1p)
c=$(sed -n 's/^Max calls per worker per hour (whole number):[[:space:]]*//p' "$f" | sed -n 1p)
q=$(sed -n 's/^Questions go to a person when:[[:space:]]*//p' "$f" | sed -n 1p)
for n in "$r" "$c"; do
  [ -z "$n" ] && continue
  case "$n" in *[!0-9]*) echo "FAIL: $f has a limit that is not a whole number"; exit 1 ;; esac
done
if [ -n "$r$c" ] && [ -z "$q" ]; then echo "FAIL: $f sets limits but no question route"; exit 1; fi
echo "PASS: $f"
