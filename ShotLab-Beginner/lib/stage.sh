# Assign a different temporary folder for every demonstration.
require_original
paths
stage=$(mktemp -d "/tmp/shotlab.XXXXXXXX")
cp "$original" "$stage/shot"
chmod 400 "$stage/shot"
cmp -s "$original" "$stage/shot" || fail 'The copy does not match the original app.'
printf 'Only the compiled program was copied to %s\n' "$stage"
cd "$stage"
ls -1
