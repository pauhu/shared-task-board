#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a handoff with no task id, input hash, output hash or next holder, or a hash that is not hex.
[ -d handoffs ] || { echo "FAIL: handoffs/ is missing"; exit 1; }
for f in handoffs/*.md; do
  [ -e "$f" ] || continue
  case "$f" in handoffs/TEMPLATE.md) continue ;; esac
  for k in "Task id" "Input hash" "Output hash" "Next holder"; do
    [ -n "$(sed -n "s/^$k:[[:space:]]*//p" "$f" | sed -n 1p)" ] || { echo "FAIL: $f has a blank $k"; exit 1; }
  done
  for k in "Input hash" "Output hash"; do
    h=$(sed -n "s/^$k:[[:space:]]*//p" "$f" | sed -n 1p)
    case "$h" in *[!0-9a-f]*) echo "FAIL: $f has a $k that is not hex"; exit 1 ;; esac
    [ "${#h}" -ge 8 ] || { echo "FAIL: $f has a $k shorter than 8 characters"; exit 1; }
  done
done
echo "PASS: handoffs/"
