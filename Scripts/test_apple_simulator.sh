#!/bin/bash
set -euo pipefail

platform="${1:?Pass iOS, tvOS, watchOS, or visionOS}"
case "$platform" in
    iOS|tvOS|watchOS|visionOS) ;;
    *) echo "Unsupported simulator platform: $platform" >&2; exit 2 ;;
esac

scheme=BrainzKit-Package
destinations="$(xcodebuild -scheme "$scheme" -showdestinations)"
# Use Xcode's compatible destinations, since available simulator names vary by runner image.
device="$(awk -v platform="$platform Simulator" '
    index($0, "platform:" platform ",") && $0 !~ /variant:/ && $0 ~ /OS:/ {
        if (match($0, /id:[A-Fa-f0-9-]+,/)) {
            id = substr($0, RSTART + 3, RLENGTH - 4)
            if (length(id) == 36 && first == "") first = id
        }
    }
    END { print first }
' <<< "$destinations")"
if [[ -z "$device" ]]; then
    echo "No compatible $platform simulator is installed." >&2
    echo "$destinations" >&2
    exit 1
fi

xcodebuild test -scheme "$scheme" \
    -destination "platform=$platform Simulator,id=$device" \
    -derivedDataPath ".build/simulator-$platform" \
    -parallel-testing-enabled NO \
    CODE_SIGNING_ALLOWED=NO
