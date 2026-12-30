#!/bin/bash
# Use the compiled ShotLab demo only. Keep the project-specific config in
# this one temporary folder, and create it only if the user explicitly asks.
source "$(dirname "$0")/lib/base.sh"
source lib/stage.sh
command -v opencode >/dev/null || fail 'Install the OpenCode CLI. See Start-Here.html.'
command -v unsloth >/dev/null || fail 'Check the Unsloth command. See Start-Here.html.'
command -v node >/dev/null || fail 'Install Node.js first. See step 7 in Start-Here.html.'

# On macOS /tmp is a symlink. Use one physical path for OpenCode and the prompt.
cd -P "$stage"
stage=$PWD
printf '\nStaged file: %s/shot\nKeep your model loaded in Unsloth.\n' "$stage"
check_live(){
    node "$ROOT/lib/check-rea.cjs"
}
add_local(){
    local npx_path
    npx_path=$(command -v npx) || fail 'Install Node with npx first.'
    [ -x "$npx_path" ] || fail 'Could not find the npx executable.'
    [ -d "${GHIDRA_INSTALL_DIR:-}/Ghidra" ] && [ -x "${JAVA_HOME:-}/bin/javac" ] &&
        [ -n "${JAVA_HOME:-}" ] && [ -n "${GHIDRA_INSTALL_DIR:-}" ] ||
        fail 'Check the Ghidra and JDK paths with bash check.command before trying local setup.'
    [ ! -e opencode.json ] && [ ! -e opencode.jsonc ] && [ ! -e .opencode ] &&
        [ ! -L opencode.json ] && [ ! -L opencode.jsonc ] && [ ! -L .opencode ] ||
        fail 'A project configuration already exists. Leaving it untouched.'
    printf 'Registering REA in this temporary folder only.\n'
    opencode mcp add rea \
      --env "GHIDRA_INSTALL_DIR=$GHIDRA_INSTALL_DIR" \
      --env "JAVA_HOME=$JAVA_HOME" \
      --env "PATH=$(dirname "$npx_path"):$(dirname "$(command -v node)"):/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" \
      -- "$npx_path" -y rea-agents@7.2.0 mcp
}
if check_live; then
    :
else
    result=$?
    if [ "$result" -eq 3 ]; then
        printf '\nOpenCode did not list rea here. If you completed REA setup, you can add a local entry.\n'
        printf 'This writes opencode.json just in the temporary folder above. OpenCode will run\n'
        printf 'npx -y rea-agents@7.2.0 mcp, which may download REA from npm.\n'
        printf 'Type local to approve, or press Return to stop: '
        IFS= read -r choice || choice=''
        [ "$choice" = local ] || fail 'Stopped. From the project folder, run bash setup-rea.command --check.'
        add_local
        check_live || fail 'No live connection yet. See Quick fixes in Start-Here.html.'
    else
        fail 'Check the REA status above. See Quick fixes in Start-Here.html.'
    fi
fi

if [ "$os" = 'Darwin' ] && [ -x /usr/bin/pbcopy ]; then
    printf 'Optional: type copy to replace your clipboard with the ShotLab prompt including this file path. Press Return to skip: '
    IFS= read -r choice || choice=''
    if [ "$choice" = copy ]; then
        sed "s|\./shot|$stage/shot|g" "$ROOT/Prompt.txt" | /usr/bin/pbcopy
        printf 'Prompt copied. Paste it only in OpenCode after checking the selected model and REA.\n'
    fi
fi
printf 'Type go to launch OpenCode with Unsloth. Anything else cancels: '
IFS= read -r answer || answer=''
[ "$answer" = go ] || { printf 'Stopped before launch.\n'; exit 0; }
printf 'Use /models to check your local model and /mcps to confirm rea before sending the prompt.\n'

# Remember only the OpenCode session that the user agreed to start. A later
# inspection in the Ghidra desktop app will not change this association.
record=$(mktemp "$orig/.session.XXXXXXXX")
printf '%s\n' "$stage" > "$record"
mv -f "$record" "$orig/session"
unsloth start opencode
