#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a run line with a bad date, a blank set hash or runtime version, or a changed setting with no result.
f=runs.log
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' '
/^#/ || /^[[:space:]]*$/ { next }
!h { h = 1; next }
{
  if ($1 !~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/) { printf "FAIL: line %d has no date as YYYY-MM-DD\n", NR; exit 1 }
  if ($2 == "" || $3 == "") { printf "FAIL: line %d has a blank set hash or runtime version\n", NR; exit 1 }
  if ($4 !~ /^(yes|no)$/ || $5 == "") { printf "FAIL: line %d needs setting_changed yes or no and a result\n", NR; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
