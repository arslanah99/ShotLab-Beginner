#!/bin/bash
source "$(dirname "$0")/lib/base.sh"
kind=Original
source lib/build.sh
printf 'Compiling the original scoring app…\n'
compile source/award.c
printf '\nOriginal ready. 3 shot values x 721 clock settings.\n'
publish
printf 'For the opening, select 11s and shoot a 3, then 9s and shoot a 3. Watch the points awarded.\n'
