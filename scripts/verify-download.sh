#!/bin/bash
# Check either published disk image without mounting it or requiring both DMGs.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
if [[ $# != 1 || ! -f "$1" ]]; then
  echo 'Usage: bash scripts/verify-download.sh PATH_TO_DMG' >&2
  exit 2
fi
name="$(basename "$1")"
expected="$(awk -v name="$name" '$2 == name {print $1}' "$root/checksums/v0.5.3.txt")"
if [[ ! "$expected" =~ ^[0-9a-f]{64}$ ]]; then
  echo "Unrecognized LocalLink v0.5.3 disk image" >&2
  exit 1
fi
actual="$(/usr/bin/shasum -a 256 < "$1")"
if [[ "${actual%% *}" != "$expected" ]]; then
  echo "Checksum mismatch for $name" >&2
  exit 1
fi
echo "Verified $name"
