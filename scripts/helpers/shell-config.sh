#!/usr/bin/env bash
#
# Helpers for writing shell config, so re-running setup.sh doesn't duplicate lines.

# append_once LINE FILE: append LINE to FILE unless FILE already contains that exact line.
append_once() {
  touch "$2"
  grep -qxF -- "$1" "$2" || echo "$1" >> "$2"
}
