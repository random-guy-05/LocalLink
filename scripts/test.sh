#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/variant.sh"
scratch="$root/build/tests"
if [[ "$variant" == legacy ]]; then scratch+="-legacy"; fi
mkdir -p "$scratch"
cd "$root"

run_test() {
  local binary="$scratch/$1"
  shift
  /usr/bin/xcrun swiftc -target "$(uname -m)-apple-macosx$minimum" -D "$define" \
    -parse-as-library Sources/Transport.swift "$@" -o "$binary"
  "$binary"
}

run_test native-transport Tests/NativeTransport.swift
media=(Sources/DisplayAndSessionSettings.swift Sources/Video.swift Sources/Audio.swift)
if [[ "${LOCALLINK_SKIP_HARDWARE_TEST:-0}" != 1 ]]; then
  run_test native-video "${media[@]}" Tests/NativeVideo.swift
fi
run_test native-session "${media[@]}" Sources/SessionModel.swift Sources/Permissions.swift \
  Sources/RemoteCanvas.swift Tests/SessionRegression.swift
