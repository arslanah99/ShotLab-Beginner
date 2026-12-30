#!/bin/bash
source "$(dirname "$0")/lib/base.sh"
source lib/stage.sh
macopen "$stage"
printf 'Create a non-shared project outside the folder shown. Import shot and find award under Functions.\n'
if [ -n "${GHIDRA_INSTALL_DIR:-}" ] && [ -x "$GHIDRA_INSTALL_DIR/ghidraRun" ]; then
  "$GHIDRA_INSTALL_DIR/ghidraRun"
elif command -v ghidraRun >/dev/null; then
  ghidraRun
else
  fail 'Open Ghidra manually and import the file shown in Finder.'
fi
