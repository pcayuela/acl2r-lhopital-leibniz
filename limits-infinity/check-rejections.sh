#!/bin/bash
# Every call in rejections.lsp must be refused, with no theorem left behind
ACL2R=${ACL2R:-saved_acl2r}
n=$(grep -c '^(deftendsto' rejections.lsp)
( echo '(ld "rejections.lsp" :ld-error-action :continue)'
  for i in $(seq $n); do echo "(pe 'bad-$i)"; done ) | "$ACL2R" > rejections.out 2>&1
refused=$(grep -a -c 'ACL2 Error in DEFTENDSTO' rejections.out)
absent=$(grep -a -c 'ACL2 Error in :PE:' rejections.out)
echo "cases $n, refused with a message $refused, theorems absent $absent"
[ "$refused" = "$n" ] && [ "$absent" = "$n" ]
