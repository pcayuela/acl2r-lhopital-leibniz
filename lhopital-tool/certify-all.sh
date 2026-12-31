#!/bin/bash
# Certify every book from scratch, in dependency order, then run the rejections.
# usage: ACL2R=/path/to/saved_acl2r bash certify-all.sh
# The four books in ../lhopital must be certified first (../lhopital/certify-all.sh).
# No skip-proofs, no defaxiom and no trust tags are allowed.
ACL2R=${ACL2R:-saved_acl2r}
export ACL2R
cd "$(dirname "$0")" || exit 1
for book in polynomials mean-value elementary smooth smooth-limits expressions \
            lhopital-tool examples examples-transcendental statement-check; do
  rm -f "$book.cert"
  start=$SECONDS
  echo "(certify-book \"$book\" 0 t :skip-proofs-okp nil :defaxioms-okp nil :ttags nil) (good-bye)" \
    | "$ACL2R" > "$book.out" 2>&1
  if [ ! -f "$book.cert" ]; then
    echo "FAILED: $book (see $book.out)"; exit 1
  fi
  echo "certified: $book ($((SECONDS - start)) s)"
done
bash check-rejections.sh
