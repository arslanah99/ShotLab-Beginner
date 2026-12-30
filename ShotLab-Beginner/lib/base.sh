# Compatibility target: /bin/bash 3.2 on macOS. Work only in this project.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$PWD
umask 077
fail(){ printf '\nShotLab: %s\n' "$*" >&2; exit 1; }
os=$(uname -s)
digest(){ shasum -a 256 < "$1" | awk '{print $1}'; }
macopen(){
    if [ "$os" = Darwin ] && [ "${SHOTLAB_NO_OPEN:-0}" != 1 ]; then
        /usr/bin/open "$1" || printf 'Open %s in Finder.\n' "$1"
    fi
}
require_original(){
    orig="$ROOT/out/Original"
    [ -d "$orig" ] && [ ! -L "$orig" ] && [ -f "$orig/digest" ] || fail 'Build the original first with bash build.command.'
    original="$orig/ShotLab-Original.app/Contents/MacOS/shot"
    [ -f "$original" ] && [ ! -L "$original" ] && [ "$(digest "$original")" = "$(cat "$orig/digest")" ] || fail 'The original binary changed. Run bash build.command again.'
}
paths(){
    export HOMEBREW_NO_AUTO_UPDATE=1
    PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$HOME/.opencode/bin"
    local b prefix
    b=$(command -v brew || true)
    prefix=${HOMEBREW_PREFIX:-${b%/bin/brew}}
    if [ -n "$prefix" ]; then
        if [ -x "$prefix/opt/node@24/bin/node" ]; then PATH="$prefix/opt/node@24/bin:$PATH"; fi
        if [ -z "${GHIDRA_INSTALL_DIR:-}" ] && [ -d "$prefix/opt/ghidra/libexec" ]; then export GHIDRA_INSTALL_DIR="$prefix/opt/ghidra/libexec"; fi
        if [ -z "${JAVA_HOME:-}" ] && [ -x "$prefix/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home/bin/javac" ]; then export JAVA_HOME="$prefix/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home"; fi
    fi
    if [ -z "${JAVA_HOME:-}" ] && [ -x /usr/libexec/java_home ]; then
        JAVA_HOME=$(/usr/libexec/java_home -F -v 25 2>/dev/null || true)
    fi
    if [ -n "${JAVA_HOME:-}" ]; then export JAVA_HOME; PATH="$JAVA_HOME/bin:$PATH"; fi
    export PATH
}
