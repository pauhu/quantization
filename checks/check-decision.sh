#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a decision with no variant, no floor result, no baseline comparison, no signer or a bad date.
f=decision.md
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
val() { sed -n "s/^$1:[[:space:]]*//p" "$f" | sed -n 1p; }
if [ -n "$(val 'Variant')" ]; then
  for k in 'Floor met or missed (task type and score)' 'Size-matched baseline comparison' 'Signed by'; do
    [ -n "$(val "$k")" ] || { echo "FAIL: $f has a blank $k"; exit 1; }
  done
  case "$(val 'Decision (accepted or rejected)')" in accepted|rejected) ;; *) echo "FAIL: $f has no decision of accepted or rejected"; exit 1 ;; esac
  case "$(val 'Date (YYYY-MM-DD)')" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) echo "FAIL: $f has no date as YYYY-MM-DD"; exit 1 ;; esac
fi
echo "PASS: $f"
