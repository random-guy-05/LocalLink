# Shared by build.sh, release.sh and test.sh.
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version="0.5.3"
variant="${LOCALLINK_VARIANT:-modern}"
case "$variant" in
  modern)
    minimum="14.0"
    app="$root/dist/LocalLink.app"
    suffix="universal"
    define=LOCALLINK_STANDARD
    ;;
  legacy)
    minimum="12.3"
    app="$root/dist/legacy/LocalLink.app"
    suffix="legacy-macos$minimum-universal"
    define=LOCALLINK_LEGACY
    ;;
  *) echo "Unknown build variant: $variant" >&2; exit 1 ;;
esac
