; Calls that must be rejected.  Run with check-rejections.sh, which compares the
; message of each one with the text after "expect:".

(include-book "lhopital-tool")
(defun slow-cube (n x) (if (zp n) 1 (* x (slow-cube (1- n) x))))

; case 1 expect: the limit is 3/2, not 2
(apply-lhopital bad :f (- (* x x x) 1) :g (- (* x x) 1) :at 1 :limit 2)

; case 2 expect: the derivative of :G is 0 at every point near 1
(apply-lhopital bad :f (- x 1) :g (- (* x x) (* x x)) :at 1 :limit 0)

; case 3 expect: the quotient is not of the form 0/0
(apply-lhopital bad :f (+ x 1) :g (- (* x x) 1) :at 1 :limit 1/2)

; case 4 expect: the quotient is not of the form 0/0
(apply-lhopital bad :f (- x 1) :g (+ x 1) :at 1 :limit 0)

; case 5 expect: the quotient has no finite limit at 1
(apply-lhopital bad :f (- x 1) :g (expt (- x 1) 2) :at 1 :limit 0)

; case 6 expect: the expression :F divides by 0 at 1
(apply-lhopital bad :f (/ (- (* x x) 1) (- x 1)) :g (- x 1) :at 1 :limit 2)

; case 7 expect: is outside the scope of this tool
(apply-lhopital bad :f (abs x) :g x :at 0 :limit 1)

; case 8 expect: (IMPLIES (REALP X) (EQUAL (- (SLOW-CUBE 3 X) 1) E))
(apply-lhopital bad :f (- (slow-cube 3 x) 1) :g (- x 1) :at 1 :limit 3)

; case 9 expect: Pending lemma, needed to use :F-AS
(apply-lhopital bad :f (- (slow-cube 3 x) 1) :f-as (- (expt x 2) 1)
                :g (- x 1) :at 1 :limit 2)

; case 10 expect: Only one variable is allowed
(apply-lhopital bad :f (- x y) :g (- x 1) :at 1 :limit 1)

; case 11 expect: The value of :LIMIT must be a constant
(apply-lhopital bad :f (- x 1) :g (- x 1) :at 1 :limit infinity)

; case 12 expect: outside the scope of this tool
(apply-lhopital bad :f (- (expt x -1) 1) :g (- x 1) :at 1 :limit -1)

; case 13 expect: the limit is 1, not 2
(apply-lhopital bad :f (acl2-sine x) :g x :at 0 :limit 2)

; case 14 expect: the limit is 1/2, not 1
(apply-lhopital bad :f (- 1 (acl2-cosine x)) :g (* x x) :at 0 :limit 1)

; case 15 expect: the limit is (ACL2-EXP 1), not 1
(apply-lhopital bad :f (- (acl2-exp x) (acl2-exp 1)) :g (- x 1) :at 1 :limit 1)

; case 16 expect: the quotient has no finite limit at 0
(apply-lhopital bad :f (acl2-sine x) :g (* x x) :at 0 :limit 0)

; case 17 expect: :F tends to 1 and :G tends to 0
(apply-lhopital bad :f (acl2-cosine x) :g x :at 0 :limit 0)

; The limit of case 18 is right, but the tool does not know sine at 1.
; case 18 expect: cannot decide. Pending fact: the exact value of :F at 1
(apply-lhopital bad :f (- (acl2-sine x) (acl2-sine 1)) :g (- x 1)
                :at 1 :limit (acl2-cosine 1))

; case 19 expect: is outside the scope of this tool
(apply-lhopital bad :f (* x (acl2-sine (/ x))) :g x :at 0 :limit 0)

; case 20 expect: The first 8 derivatives of the denominator are all 0
(apply-lhopital bad :f x :g (- (acl2-sine x) (acl2-sine x)) :at 0 :limit 0)

; The limit of case 21 is right, but its proof needs that e is not 2.
; case 21 expect: whose value at 0 is (+ (ACL2-EXP 1) -2), is not 0
(apply-lhopital bad :f x :g (- (* (acl2-exp 1) x) (* 2 x)) :at 0
                :limit (/ (- (acl2-exp 1) 2)))

; The checks above only explain the problem.  Here they are skipped, and the
; events for a wrong limit go straight to ACL2, which does not prove them.
; case 22 expect: ACL2 Error [Failure] in ( DEFTHM BAD-CHECK
(make-event
 (value (lht-events 'bad '(- (* x x x) 1) '(- (* x x) 1) 'x 1 2 1
                    '(binary-+ '-1 (binary-* x (binary-* x x)))
                    '(binary-+ '-1 (binary-* x x))
                    ''2 nil nil nil nil nil)))

; case 23 expect: ACL2 Error [Failure] in ( DEFTHM BAD-CHECK
(make-event
 (value (lht-events 'bad '(acl2-sine x) 'x 'x 0 2 1
                    '(acl2-sine x) 'x ''2 nil nil nil nil nil)))

; Nothing remains after the rejected calls.
; case 24 expect: The object BAD-TENDS-TO is not a logical name
:pe bad-tends-to
