#!/bin/bash
# Certify the four books from scratch, in dependency order.
# usage: ACL2R=/path/to/saved_acl2r bash certify-all.sh
# No skip-proofs, no defaxiom and no trust tags are allowed.
ACL2R=${ACL2R:-saved_acl2r}
cd "$(dirname "$0")" || exit 1
for book in rolle lhopital lhopital-two-sided example; do
  rm -f "$book.cert"
  echo "(certify-book \"$book\" 0 t :skip-proofs-okp nil :defaxioms-okp nil :ttags nil) (good-bye)" \
    | "$ACL2R" > "$book.out" 2>&1
  if [ ! -f "$book.cert" ]; then
    echo "FAILED: $book (see $book.out)"; exit 1
  fi
  echo "certified: $book"
done
