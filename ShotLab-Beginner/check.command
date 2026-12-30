#!/bin/bash
# ShotLab / read-only Mac inventory. Run with bash check.command.
# No installation, launches of clients, REA registration or configuration edits.
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ANALYTICS=1
export LC_ALL=C
os=$(uname -s)
cpu=$(uname -m)
build_ok=0
agent_ok=1
line() { printf '  %-7s %s\n' "$1" "$2"; }
needs() { agent_ok=0; line CHECK "$1"; }

printf '\nSHOTLAB   /   local setup check\n\n1. Build the demo\n'
if [ "$os" = Darwin ]; then
    if [ "$cpu" = arm64 ]; then
        line OK 'Apple Silicon Mac'
        mac_ver=$(/usr/bin/sw_vers -productVersion 2>/dev/null)
        if [ "${mac_ver%%.*}" -ge 15 ] 2>/dev/null; then
            line OK "macOS $mac_ver"
        else
            needs "macOS $mac_ver. The supported Homebrew route here targets macOS 15 or newer."
        fi
    else
        line CHECK "Terminal reports $cpu. On an M-series Mac, reopen Terminal without Rosetta."
    fi
    if /usr/bin/xcode-select -p >/dev/null 2>&1 &&
        /usr/bin/xcrun --no-cache --find clang >/dev/null 2>&1; then
        line OK 'Apple C compiler found'
        build_ok=1
    else
        line CHECK 'Apple compiler unavailable. Try xcode-select --install'
    fi
else
    line INFO "This is $os / $cpu. Run this check on the Mac for Mac results."
    if command -v cc >/dev/null 2>&1; then
        line INFO 'Found a C compiler on this host.'
    fi
fi

printf '\n2. Ghidra and the optional AI walkthrough\n'
# Search common locations locally. No package manager or agent is started.
if [ "$cpu" = arm64 ]; then
    PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
else
    PATH="$PATH:/usr/local/bin:/opt/homebrew/bin"
fi
PATH="$PATH:$HOME/.local/bin:$HOME/.opencode/bin"
brew_bin=$(command -v brew 2>/dev/null)
prefix=${HOMEBREW_PREFIX:-${brew_bin%/bin/brew}}
if [ -n "$brew_bin" ]; then
    line OK 'Homebrew found'
else
    line INFO 'Homebrew unavailable. Only needed for the brew install steps.'
fi
if [ -n "$prefix" ] && [ -x "$prefix/opt/node@24/bin/node" ]; then
    PATH="$prefix/opt/node@24/bin:$PATH"
fi
export PATH
root=${GHIDRA_INSTALL_DIR:-}
if [ -z "$root" ] && [ -n "$prefix" ] && [ -d "$prefix/opt/ghidra/libexec" ]; then
    root="$prefix/opt/ghidra/libexec"
fi
if [ -z "$root" ]; then
    launcher=$(command -v ghidraRun 2>/dev/null)
    if [ -n "$launcher" ]; then root=${launcher%/*}; fi
fi
props="$root/Ghidra/application.properties"
if [ -n "$root" ] && [ -r "$props" ] && [ -x "$root/support/analyzeHeadless" ]; then
    version=$(awk -F= '$1=="application.version"{print $2;exit}' "$props")
    if printf '%s\n' "$version" | awk -F. '{exit !($1==12 && $2+0>=2)}'; then
        line OK "Ghidra $version and headless launcher found"
    else
        needs "Ghidra ${version:-version unknown}. This REA demo uses 12.2 or later in 12.x."
    fi
    if [ "$os" = Darwin ]; then
        arch=mac_x86_64
        if [ "$cpu" = arm64 ]; then arch=mac_arm_64; fi
        native_ok=0
        for sub in os build/os; do
            native="$root/Ghidra/Features/Decompiler/$sub/$arch/decompile"
            if [ -x "$native" ] && /usr/bin/file -Lb "$native" 2>/dev/null | grep -q "$cpu"; then
                native_ok=1
                break
            fi
        done
        if [ "$native_ok" = 1 ]; then
            line OK "Ghidra decompiler found for $cpu"
        else
            needs "Ghidra needs a native $cpu decompiler. Check the Homebrew build."
        fi
    fi
elif [ -n "${GHIDRA_INSTALL_DIR:-}" ]; then
    needs 'GHIDRA_INSTALL_DIR should point to the folder containing Ghidra and support.'
else
    needs 'Ghidra not detected. Set GHIDRA_INSTALL_DIR if already installed elsewhere.'
fi

jdk=${JAVA_HOME:-}
if [ -z "$jdk" ] && [ -n "$prefix" ] && [ -x "$prefix/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home/bin/javac" ]; then
    jdk="$prefix/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home"
fi
if [ -z "$jdk" ] && [ -x /usr/libexec/java_home ]; then
    jdk=$(/usr/libexec/java_home -F -v 25 2>/dev/null)
fi
if [ -n "$jdk" ] && [ -x "$jdk/bin/javac" ] && [ -x "$jdk/bin/java" ] && [ -r "$jdk/release" ]; then
    java_info=$(awk -F'"' '/^JAVA_VERSION=/{print $2;exit}' "$jdk/release")
    case "$java_info" in
        25|25.*|25+*)
            if [ "$os" = Darwin ] && ! /usr/bin/file -Lb "$jdk/bin/java" 2>/dev/null | grep -q "$cpu"; then
                needs "Use the $cpu build of JDK 25."
            else
                line OK "JDK $java_info with javac found"
            fi ;;
        *) needs "JDK ${java_info:-unknown}. This walkthrough targets JDK 25. Check JAVA_HOME." ;;
    esac
else
    needs 'JDK 25 not detected. Point JAVA_HOME to the full JDK if installed.'
fi

node_info=$(NODE_OPTIONS='' NODE_DISABLE_COMPILE_CACHE=1 node -p 'process.versions.node + " " + process.arch' 2>/dev/null)
if [ -z "$node_info" ]; then
    needs 'Node.js not found. This walkthrough uses node@24.'
elif ! printf '%s\n' "$node_info" | awk -F'[. ]' '{
    exit !(($1==22 && ($2>23 || ($2==23 && $3>=4))) ||
           ($1==24 && ($2>22 || ($2==22 && $3>=1))) ||
           ($1==26 && ($2>12 || ($2==12 && $3>=1))) || $1>26)
}'; then
    needs "Node $node_info. Use Node 24.22.1 or newer in the 24 series."
elif [ "$cpu" = arm64 ] && [ "${node_info##* }" != arm64 ]; then
    needs "Node $node_info. Use native arm64 Node on Apple Silicon."
elif command -v npm >/dev/null 2>&1 && command -v npx >/dev/null 2>&1; then
    line OK "Node $node_info with npm and npx"
else
    needs "Node $node_info found. Check for both npm and npx."
fi
for client in opencode unsloth; do
    if command -v "$client" >/dev/null 2>&1; then
        line OK "$client command found"
    else
        needs "$client CLI not on PATH. Check the installation and reopen Terminal."
    fi
done
if command -v rea >/dev/null 2>&1; then
    line INFO 'Found a rea command. The OpenCode connection is still unverified.'
else
    line INFO 'A global rea command is optional. The guide uses npx.'
fi
printf '\n3. Next steps\n'
if [ "$build_ok" = 1 ]; then
    line BUILD 'bash build.command'
else
    line BUILD 'Check the Mac compiler above before building.'
fi
if [ "$agent_ok" = 1 ] && [ "$os" = Darwin ]; then
    line AI 'For a new setup, load your model and test its tools in Start-Here.html.'
    line AI 'Quit OpenCode and use bash setup-rea.command to register REA. For a previous setup, add --check.'
else
    line AI 'Resolve any CHECK items in section 2 before using REA.'
fi
printf '\nThis inventory does not test the model or the REA connection. See Start-Here.html.\n\n'
