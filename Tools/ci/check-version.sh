#!/bin/sh
# The app version lives only in the Xcode project's MARKETING_VERSION and
# CURRENT_PROJECT_VERSION; Supporting/Info.plist references them.
set -eu
status=0
plist=Supporting/Info.plist
for key in CFBundleShortVersionString CFBundleVersion; do
  val=$(/usr/libexec/PlistBuddy -c "Print :$key" "$plist")
  case $val in
    '$('*')') ;;
    *) echo "error: $plist $key is the literal '$val'; use \$(MARKETING_VERSION) / \$(CURRENT_PROJECT_VERSION) and bump the version in the Xcode project only" >&2; status=1 ;;
  esac
done
pbx=VerbaMac.xcodeproj/project.pbxproj
for setting in MARKETING_VERSION CURRENT_PROJECT_VERSION; do
  n=$(grep -E "^[[:space:]]*$setting = " "$pbx" | sed -E 's/.*= (.*);/\1/' | sort -u | wc -l | tr -d ' ')
  if [ "$n" != 1 ]; then
    echo "error: $pbx has different $setting values in Debug and Release; set them together" >&2; status=1
  fi
done
[ $status -eq 0 ] && echo "ok: version comes only from the Xcode project"
exit $status
