#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a held-out set with a blank task type or sha256, a bad hash, or fewer than 300 examples for a task type.
f=eval/heldout.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' '
/^#/ || /^[[:space:]]*$/ { next }
!h { h = 1; for (i = 1; i <= NF; i++) c[$i] = i; next }
{
  if ($(c["task_type"])== "" || $(c["example_id"]) == "") { printf "FAIL: line %d has a blank example id or task type\n", NR; exit 1 }
  s = $(c["sha256"])
  if (s == "" || s ~ /[^0-9a-f]/ || length(s) != 64) { printf "FAIL: line %d has no 64-character hex sha256\n", NR; exit 1 }
  n[$(c["task_type"])]++
}
END {
  for (t in n) if (n[t] < 300) { printf "FAIL: task type %s has %d examples, fewer than 300\n", t, n[t]; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
