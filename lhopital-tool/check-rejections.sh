#!/bin/bash
# usage: ACL2R=/path/to/saved_acl2r bash check-rejections.sh
ACL2R=${ACL2R:-saved_acl2r}
cd "$(dirname "$0")" || exit 1
# Print a marker before each case, then look for the expected text after it.
sed -E 's/^; case ([0-9]+) expect:.*/(cw "~%=== case \1~%")/' rejections.lsp \
  | "$ACL2R" > rejections.out 2>&1
bad=0
while IFS= read -r line; do
  n=$(echo "$line" | sed -E 's/^; case ([0-9]+) .*/\1/')
  want=$(echo "$line" | sed -E 's/^; case [0-9]+ expect: *//' | tr -s ' ')
  got=$(awk -v n="$n" '/=== case /{on = ($0 ~ "=== case " n "$")} on' rejections.out \
        | tr '\n' ' ' | tr -s ' ')
  if [[ "$got" == *"$want"* ]]; then echo "case $n rejected: $want"
  else echo "case $n UNEXPECTED, wanted: $want"; bad=1; fi
done < <(grep '^; case' rejections.lsp)
exit $bad
