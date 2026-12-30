# This exercise only needs one pure C function. Validate the entire input
# before compiling it. Either argument can be returned so the tests must
# actually catch a wrong repair. Keep the submitted source intact.
{ code = code " " $0 }
END {
    gsub(/[[:space:]]+/, " ", code)
    # Tokenize punctuation without relying on non-portable awk backreferences.
    gsub(/[(]/, " ( ", code)
    gsub(/[)]/, " ) ", code)
    gsub(/[{]/, " { ", code)
    gsub(/[}]/, " } ", code)
    gsub(/,/, " , ", code)
    gsub(/;/, " ; ", code)
    gsub(/ +/, " ", code)
    sub(/^ /,"",code)
    sub(/ $/,"",code)
    if (!sub(/^int award [(] int points , int seconds [)] [{] /,"",code)) exit 1
    sub(/^[(] void [)] (seconds|points) ; /,"",code)
    if (code !~ /^return (points|seconds|[(] (points|seconds) [)]) ; [}]$/) exit 1
}
