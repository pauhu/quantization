#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a score row with a non-numeric score or memory, or a results table whose rows carry different set hashes.
[ -d results ] || { echo "FAIL: results/ is missing"; exit 1; }
for f in results/*.tsv; do
  [ -e "$f" ] || continue
  awk -F'\t' -v fn="$f" '
  /^#/ || /^[[:space:]]*$/ { next }
  !h { h = 1; for (i = 1; i <= NF; i++) c[$i] = i; next }
  {
    if ($(c["set_sha256"])== "" ) { printf "FAIL: %s line %d has no set hash\n", fn, NR; exit 1 }
    if (set == "") set = $(c["set_sha256"])
    if ($(c["set_sha256"]) != set) { printf "FAIL: %s line %d carries a different set hash\n", fn, NR; exit 1 }
    if ($(c["score"]) !~ /^[0-9.]+$/ || $(c["memory_mb"]) !~ /^[0-9.]+$/) { printf "FAIL: %s line %d has a non-numeric score or memory\n", fn, NR; exit 1 }
  }' "$f" || exit 1
done
echo "PASS: results/"
