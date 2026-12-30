#!/bin/bash
# Build a separate app using the C function submitted for this exercise.
source "$(dirname "$0")/lib/base.sh"
require_original
kind=Rebuilt
source lib/build.sh
export LC_ALL=C
[ "$#" -le 1 ] || fail 'Use bash rebuild.command, bash rebuild.command --paste or provide the path to fixed.c.'
candidate="$tmp/recovered.c"
if [ "$#" -eq 0 ] && [ -f "$orig/session" ] && [ ! -L "$orig/session" ]; then
    IFS= read -r stage < "$orig/session" || fail 'No session path. Run bash rebuild.command --paste.'
    stage_pattern='^(/private)?/tmp/shotlab[.][a-zA-Z0-9]+$'
    [[ "$stage" =~ $stage_pattern ]] ||
        fail 'Unknown session folder. Use bash rebuild.command --paste.'
    [ -d "$stage" ] && [ ! -L "$stage" ] && [ -f "$stage/shot" ] &&
       [ ! -L "$stage/shot" ] && cmp -s "$original" "$stage/shot" ||
        fail 'The analyzed file is missing or different. Reconnect with bash connect.command or use bash rebuild.command --paste after reviewing the code.'
    set -- "$stage/fixed.c"
fi
if [ "$#" -eq 0 ]; then
    printf 'No linked session. You can paste the proposed C function here.\n'
    set -- --paste
fi
if [ "$1" = --paste ]; then
    printf 'Paste just the award function, including its closing brace, then press Return.\n'
    : > "$candidate"
    while IFS= read -r row; do
        printf '%s\n' "$row" >> "$candidate"
        case "$row" in *'}'*) break ;; esac
    done
else
    case "$1" in
        /*) file=$1 ;;
        *)  file="$ROOT/$1" ;;
    esac
    [ -f "$file" ] && [ ! -L "$file" ] ||
        fail 'No fixed.c yet. Ask OpenCode to write it using Fix.txt or run bash rebuild.command --paste.'
    [ "$(wc -c < "$file")" -le 4096 ] || fail 'Use only the small award function.'
    cp "$file" "$candidate"
fi
# Check and compile the same private copy. Reject binary content and control codes.
[ -s "$candidate" ] && [ "$(wc -c < "$candidate")" -le 4096 ] &&
    tr -cd '\011\012\015\040-\176' < "$candidate" | cmp -s - "$candidate" &&
    awk -f lib/check-function.awk "$candidate" ||
    fail 'Use only int award(int points, int seconds) with an optional (void)seconds; and a single return of an argument. Remove comments and Markdown fences.'
printf '\nProposed scoring function\n\n'
cat "$candidate"
printf '\nType build to compile and test it. Anything else cancels: '
IFS= read -r confirm || fail 'No confirmation.'
[ "$confirm" = build ] || { printf 'Cancelled.\n'; exit 0; }
"$original" --scores > "$tmp/baseline"
validate_scores "$tmp/baseline"
digest "$original" > "$tmp/original-digest"
compile "$candidate"
if ! awk -f lib/compare.awk "$tmp/baseline" "$tmp/scores" | tee "$tmp/comparison.txt"; then
    fail 'No app was replaced. Review the proposed fix and rerun bash rebuild.command.'
fi
publish
printf 'In each window, click Reset, 10s, then 3 PTS. Compare Last shot.\n'
