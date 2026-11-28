#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a filled-in question with a memory limit not in MB or GB, a non-numeric floor, or no device, runtime or date.
f=question.md
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
val() { sed -n "s/^$1:[[:space:]]*//p" "$f" | sed -n 1p; }
if [ -n "$(val 'Task')" ]; then
  case "$(val 'Memory limit (number with unit MB or GB)')" in
    [0-9]*MB|[0-9]*GB|[0-9]*.[0-9]*MB|[0-9]*.[0-9]*GB) ;;
    *) echo "FAIL: $f has no memory limit in MB or GB"; exit 1 ;;
  esac
  case "$(val 'Quality floor (number)')" in ''|*[!0-9.]*) echo "FAIL: $f has no numeric quality floor"; exit 1 ;; esac
  [ -n "$(val 'Quality floor score name')" ] || { echo "FAIL: $f names no score for its floor"; exit 1; }
  [ -n "$(val 'Device')" ] && [ -n "$(val 'Runtime version')" ] || { echo "FAIL: $f has no device or runtime version"; exit 1; }
  case "$(val 'Date (YYYY-MM-DD)')" in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) echo "FAIL: $f has no date as YYYY-MM-DD"; exit 1 ;; esac
fi
echo "PASS: $f"
