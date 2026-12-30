# Sourced by the original and reconstruction scripts.
command -v cc >/dev/null || fail 'C compiler missing. On Mac use xcode-select --install and finish installation first.'
[ ! -L out ] || fail 'Use a regular folder for out.'
mkdir -p out
tmp=$(mktemp -d "$ROOT/out/.working.XXXXXXXX")
trap 'if [ -d "$tmp" ]; then rm -rf -- "$tmp"; fi' EXIT
app="ShotLab-$kind.app"
dir="$tmp/$app/Contents"
mkdir -p "$dir/MacOS" "$dir/Resources"
bin="$dir/MacOS/shot"
compile(){
    local rule=$1
    if [ "$os" = Darwin ] && [ "${SHOTLAB_BROWSER:-0}" != 1 ]; then
        # Compile C and Objective-C separately to keep ARC flags local to the UI.
        /usr/bin/xcrun --sdk macosx clang -O0 -fno-inline -fobjc-arc -c source/window.m -o "$tmp/window.o"
        /usr/bin/xcrun --sdk macosx clang -O0 -fno-inline -DNATIVE_MAC source/main.c "$rule" "$tmp/window.o" -framework Cocoa -framework WebKit -lobjc -o "$bin"
        rm -f "$tmp/window.o"
        cat >"$dir/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>shot</string>
<key>CFBundleName</key><string>ShotLab $kind</string>
<key>CFBundleDisplayName</key><string>ShotLab $kind</string>
<key>CFBundleIdentifier</key><string>local.shotlab.$kind</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
        /usr/bin/plutil -lint "$dir/Info.plist" >/dev/null
    else
        cc -std=c11 -Wall -Wextra -pedantic -O0 -fno-inline source/main.c "$rule" -o "$bin"
    fi
    sed "s/__BUILD__/$kind/g" web/court.html >"$dir/Resources/Court.html"
    if [ "$os" = Darwin ] && [ "${SHOTLAB_BROWSER:-0}" != 1 ]; then
        /usr/bin/codesign --force --sign - "$tmp/$app"
        /usr/bin/codesign --verify "$tmp/$app"
    fi
    digest "$bin" >"$tmp/digest"
    "$bin" --scores >"$tmp/scores"
    validate_scores "$tmp/scores"
    awk 'NR==FNR {s=s sep $1; sep=",";next} {sub(/__NATIVE_POINTS__/, s);print}' "$tmp/scores" "$dir/Resources/Court.html" >"$tmp/Court.html"
}
validate_scores(){
    awk 'NF!=1||$0!~/^[0-9]+$/||$1>99{bad=1}END{exit (bad||NR!=2163)}' "$1" || fail 'Invalid score list. Nothing published.'
}
publish(){
    if [ -e "out/$kind" ] || [ -L "out/$kind" ]; then
       [ ! -L out/history ] || fail "Use a regular directory for out/history."
       mkdir -p out/history
       mv "out/$kind" "out/history/$kind-${tmp##*.}"
    fi
    mv "$tmp" "out/$kind"
    trap - EXIT
    if [ "$os" = Darwin ] && [ "${SHOTLAB_BROWSER:-0}" != 1 ]; then
        printf 'Saved out/%s/%s and out/%s/Court.html\n' "$kind" "$app" "$kind"
    else
        printf 'Saved the scoring executable and out/%s/Court.html\n' "$kind"
    fi
    if [ "${SHOTLAB_BROWSER:-0}" = 1 ]; then
        macopen "$ROOT/out/$kind/Court.html"
    elif [ "$os" = Darwin ]; then
        macopen "$ROOT/out/$kind/$app"
    fi
}
