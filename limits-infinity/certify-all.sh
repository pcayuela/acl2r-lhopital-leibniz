#!/bin/bash
# Certify every book, in order, and check the calls that must be refused.
# Usage: ACL2R=/path/to/saved_acl2r ./certify-all.sh
# ../lhopital, ../lhopital-tool and ../limits must be certified first.
cd "$(dirname "$0")" || exit 1
export ACL2R=${ACL2R:-saved_acl2r}
for b in tends close-values tends-rules tends-algebra cauchy tends-exponential tends-logarithm tends-value tends-lhopital lhopital-value deftendsto tends-examples tends-statements lhopital-examples lhopital-statements logarithm-examples logarithm-statements; do
  s=$(date +%s)
  rm -f "$b.cert"
  echo "(certify-book \"$b\" 0 t :skip-proofs-okp nil :defaxioms-okp nil :ttags nil) (good-bye)" | "$ACL2R" > "$b.out" 2>&1
  if [ -f "$b.cert" ]; then echo "$b OK ($(($(date +%s)-s)) s)"
  else echo "$b FAILED, see $b.out"; exit 1; fi
done
bash check-rejections.sh
