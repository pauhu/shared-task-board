#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a review with no verdict of SHIP or REVISE, or where the reviewer is the producer.
[ -d reviews ] || { echo "FAIL: reviews/ is missing"; exit 1; }
for f in reviews/*.md; do
  [ -e "$f" ] || continue
  case "$f" in reviews/TEMPLATE.md) continue ;; esac
  p=$(sed -n 's/^Producer:[[:space:]]*//p' "$f" | sed -n 1p)
  r=$(sed -n 's/^Reviewer:[[:space:]]*//p' "$f" | sed -n 1p)
  v=$(sed -n 's/^Verdict (SHIP or REVISE):[[:space:]]*//p' "$f" | sed -n 1p)
  [ -n "$p" ] && [ -n "$r" ] || { echo "FAIL: $f has no producer or reviewer"; exit 1; }
  [ "$p" != "$r" ] || { echo "FAIL: $f has the producer as its reviewer"; exit 1; }
  case "$v" in SHIP|REVISE) ;; *) echo "FAIL: $f has no verdict of SHIP or REVISE"; exit 1 ;; esac
done
echo "PASS: reviews/"
