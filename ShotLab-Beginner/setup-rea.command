#!/bin/bash
# Review with --preview, register interactively, or verify with --check.
source "$(dirname "$0")/lib/base.sh"
paths
command -v npx >/dev/null || fail 'Install Node with npm and npx first. See Start-Here.html.'
command -v opencode >/dev/null || fail 'Install the OpenCode CLI first. See Start-Here.html.'
[ "$(id -u)" != 0 ] || fail 'Use your normal Mac user account. Do not run as root or with sudo.'
cd "$HOME"
printf '\nShotLab / REA for OpenCode. npm may ask to download rea-agents@7.2.0.\n'
case "${1:-}" in
  --preview)
    printf 'Preview only. This will not apply a new REA registration.\n'
    npx rea-agents@7.2.0 setup --client opencode --dry-run
    exit ;;
  --check)
    printf 'Checking OpenCode and the Ghidra provider. No registration changes.\n'
    npx rea-agents@7.2.0 doctor --client opencode --provider ghidra --json
    printf '\nThe scoped check passed. Keep Unsloth open with your local model loaded.\n'
    exit ;;
  '') ;;
  *) fail 'Choose --preview, --check, or no argument for first-time registration.' ;;
esac
printf 'Quit OpenCode first. This step can change your user settings after review.\n'
printf 'Type setup to test Ghidra and review the OpenCode plan. Anything else cancels: '
IFS= read -r answer
[ "$answer" = setup ] || { printf 'Cancelled.\n'; exit 0; }
printf '\n1 / 3   Checking Ghidra\n'
npx rea-agents@7.2.0 doctor --provider ghidra --json || fail 'Ghidra check failed. Read the failing check above. See Start-Here.html before retrying.'
printf '\n2 / 3   Review the proposed OpenCode changes. You can decline.\n'
npx rea-agents@7.2.0 setup --client opencode
printf '\n3 / 3   Checking the saved registration and Ghidra\n'
npx rea-agents@7.2.0 doctor --client opencode --provider ghidra --json || fail 'No healthy registration yet. If setup was cancelled, no new connection is expected. See Start-Here.html.'
printf '\nThe scoped check passed. The next step is a real connection from OpenCode.\n'
