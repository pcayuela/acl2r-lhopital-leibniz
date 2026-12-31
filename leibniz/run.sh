#!/bin/bash
# run.sh BOOK : one logged certification attempt; on failure, load everything to list failures
b=$1; n=$(( $(grep -c '^attempt' attempts.log 2>/dev/null) + 1 )); s=$(date -u +%T)
A=${ACL2R:-saved_acl2r}
echo "(certify-book \"$b\" ?)" | timeout 55 $A > $b.out 2>&1
if [ -f $b.cert ] && [ $b.cert -nt $b.lisp ]; then r=OK; else r=FAIL; fi
echo "attempt $n book $b start $s end $(date -u +%T) $r" | tee -a attempts.log
if [ $r = FAIL ]; then
 printf '(set-inhibit-output-lst (quote (proof-tree event)))\n(ld "%s.lisp" :ld-error-action :continue)\n' $b | timeout 55 $A > $b.ldout 2>&1
 grep -A3 "ACL2 Error \[Failure\]\|ACL2 Error" $b.ldout | grep "ACL2 Error" | cut -c1-200 | head -40
fi
