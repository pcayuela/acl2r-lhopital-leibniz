; An instance of L'Hopital's rule in ACL2(r). [AI-generated: Claude]
;
; (x^3 - 1)/(x^2 - 1) tends to 3/2 as x tends to 1, from both sides.
;
; The quotient is 0/0 at 1.  The theorem lhopital-two-sided is instantiated with
; f(x) = x^3 - 1, g(x) = x^2 - 1, p = 1 and r = 1.

(in-package "ACL2")

(include-book "lhopital-two-sided")
(local (include-book "arithmetic-5/top" :dir :system))

(defun ex-f (x) (- (* x x x) 1))
(defun ex-g (x) (- (* x x) 1))
(defun ex-df (x) (* 3 x x))
(defun ex-dg (x) (* 2 x))
(defun ex-p () 1)
(defun ex-r () 1)
(defun ex-f-limit-delta (eps) (/ eps 7))
(defun ex-g-limit-delta (eps) (/ eps 3))
(defun ex-f-derivative-delta (x eps) (declare (ignore x)) (/ eps 6))
(defun ex-g-derivative-delta (x eps) (declare (ignore x)) eps)

(defun ex-near (x)
  (and (realp x)
       (not (equal x (ex-p)))
       (< (abs (- x (ex-p))) (ex-r))))

; The statements of the limits, for these functions

(defun-sk ex-derivative-ratio-within (l eps delta)
  (forall (x)
          (implies (and (ex-near x) (< (abs (- x (ex-p))) delta))
                   (< (abs (- (/ (ex-df x) (ex-dg x)) l)) eps))))

(defun-sk ex-derivative-ratio-has-delta (l eps)
  (exists (delta)
          (and (realp delta) (< 0 delta)
               (ex-derivative-ratio-within l eps delta))))

(defun-sk ex-derivative-ratio-tends-to (l)
  (forall (eps)
          (implies (and (realp eps) (< 0 eps))
                   (ex-derivative-ratio-has-delta l eps))))

(defun-sk ex-ratio-within (l eps delta)
  (forall (x)
          (implies (and (ex-near x) (< (abs (- x (ex-p))) delta))
                   (< (abs (- (/ (ex-f x) (ex-g x)) l)) eps))))

(defun-sk ex-ratio-has-delta (l eps)
  (exists (delta)
          (and (realp delta) (< 0 delta)
               (ex-ratio-within l eps delta))))

(defun-sk ex-ratio-tends-to (l)
  (forall (eps)
          (implies (and (realp eps) (< 0 eps))
                   (ex-ratio-has-delta l eps))))

; ---------------------------------------------------------------------------
; The hypotheses hold
; ---------------------------------------------------------------------------

(local
 (defthm product-bound-0
   (implies (and (realp w) (realp k) (realp q) (< 0 k) (< w q))
            (< (* w k) (* q k)))
   :rule-classes nil))

(local
 (defthm product-bound-1
   (implies (and (realp w) (realp k) (realp eps) (< 0 k) (< w (/ eps k)))
            (< (* w k) eps))
   :hints (("Goal" :use ((:instance product-bound-0 (q (/ eps k))))))
   :rule-classes nil))

(local
 (defthm product-bound-2
   (implies (and (realp w) (realp v) (realp k) (<= 0 w) (<= v k))
            (<= (* w v) (* w k)))
   :hints (("Goal" :nonlinearp t))
   :rule-classes nil))

(local
 (defthm abs-of-product
   (implies (and (realp u) (realp v) (<= 0 v))
            (and (equal (abs (* u v)) (* (abs u) v))
                 (realp (abs u))
                 (<= 0 (abs u))))
   :hints (("Goal" :cases ((< u 0) (equal u 0)) :nonlinearp t))
   :rule-classes nil))

(local
 (defthm product-bound
   (implies (and (realp u) (realp v) (realp k) (realp eps)
                 (< 0 eps) (< 0 k) (<= 0 v) (<= v k)
                 (< (abs u) (/ eps k)))
            (< (abs (* u v)) eps))
   :hints (("Goal" :use (abs-of-product
                         (:instance product-bound-1 (w (abs u)))
                         (:instance product-bound-2 (w (abs u))))
            :in-theory (theory 'minimal-theory)))
   :rule-classes nil))

(local
 (defthm realp-abs
   (implies (realp u)
            (and (realp (abs u)) (acl2-numberp (abs u))))))

(local
 (defthm near-bounds
   (implies (ex-near x) (and (realp x) (< 0 x) (< x 2)))
   :rule-classes (:rewrite :forward-chaining)))

(local
 (defthm square-bounds
   (implies (and (realp x) (< 0 x) (< x 2))
            (and (< 0 (* x x)) (< (* x x) 4)))
   :hints (("Goal" :nonlinearp t))
   :rule-classes nil))

(local
 (defthm ex-real-values
   (implies (ex-near x)
            (and (realp (ex-f x)) (realp (ex-g x))
                 (realp (ex-df x)) (realp (ex-dg x))))
   :rule-classes nil))

(local
 (defthm ex-f-limit
   (implies (and (realp eps) (< 0 eps))
            (and (realp (ex-f-limit-delta eps))
                 (< 0 (ex-f-limit-delta eps))
                 (implies (and (ex-near x)
                               (< (abs (- x (ex-p))) (ex-f-limit-delta eps)))
                          (< (abs (ex-f x)) eps))))
   :hints (("Goal" :use (near-bounds square-bounds
                         (:instance product-bound (u (- x 1)) (k 7)
                                    (v (+ (* x x) x 1))))
            :in-theory (disable abs ex-near)))
   :rule-classes nil))

(local
 (defthm ex-g-limit
   (implies (and (realp eps) (< 0 eps))
            (and (realp (ex-g-limit-delta eps))
                 (< 0 (ex-g-limit-delta eps))
                 (implies (and (ex-near x)
                               (< (abs (- x (ex-p))) (ex-g-limit-delta eps)))
                          (< (abs (ex-g x)) eps))))
   :hints (("Goal" :use (near-bounds
                         (:instance product-bound (u (- x 1)) (k 3)
                                    (v (+ x 1))))
            :in-theory (disable abs ex-near)))
   :rule-classes nil))

(local
 (defthm cancel-factor
   (implies (and (realp a) (realp e) (not (equal e 0)))
            (equal (/ (* e a) e) a))
   :rule-classes nil))

(local
 (defthm ex-f-factor
   (implies (and (realp x) (realp y))
            (and (equal (- (ex-f y) (ex-f x)) (* (- y x) (+ (* y y) (* y x) (* x x))))
                 (equal (- (+ (* y y) (* y x) (* x x)) (ex-df x)) (* (- y x) (+ y x x)))
                 (realp (- y x))
                 (realp (+ (* y y) (* y x) (* x x)))
                 (implies (not (equal y x)) (not (equal (- y x) 0)))))
   :rule-classes nil))

(local
 (defthm ex-f-quotient
   (implies (and (realp x) (realp y) (not (equal y x)))
            (equal (- (/ (- (ex-f y) (ex-f x)) (- y x)) (ex-df x))
                   (* (- y x) (+ y x x))))
   :hints (("Goal" :use (ex-f-factor
                         (:instance cancel-factor (e (- y x)) (a (+ (* y y) (* y x) (* x x)))))
            :in-theory (theory 'minimal-theory)))
   :rule-classes nil))

(local
 (defthm ex-g-factor
   (implies (and (realp x) (realp y))
            (and (equal (- (ex-g y) (ex-g x)) (* (- y x) (+ y x)))
                 (equal (- (+ y x) (ex-dg x)) (* (- y x) 1))
                 (realp (- y x))
                 (realp (+ y x))
                 (implies (not (equal y x)) (not (equal (- y x) 0)))))
   :rule-classes nil))

(local
 (defthm ex-g-quotient
   (implies (and (realp x) (realp y) (not (equal y x)))
            (equal (- (/ (- (ex-g y) (ex-g x)) (- y x)) (ex-dg x))
                   (* (- y x) 1)))
   :hints (("Goal" :use (ex-g-factor
                         (:instance cancel-factor (e (- y x)) (a (+ y x))))
            :in-theory (theory 'minimal-theory)))
   :rule-classes nil))

(local
 (defthm ex-f-derivative-bound
   (implies (and (ex-near x) (realp eps) (< 0 eps)
                 (ex-near y) (not (equal y x))
                 (< (abs (- y x)) (ex-f-derivative-delta x eps)))
            (and (realp x) (realp y)
                 (< (abs (* (- y x) (+ y x x))) eps)))
   :hints (("Goal" :use (near-bounds (:instance near-bounds (x y))
                         (:instance product-bound (u (- y x)) (k 6) (v (+ y x x))))
            :in-theory (disable abs ex-near)))
   :rule-classes nil))

(local
 (defthm ex-f-derivative-delta-positive
   (implies (and (realp eps) (< 0 eps))
            (and (realp (ex-f-derivative-delta x eps))
                 (< 0 (ex-f-derivative-delta x eps))))
   :rule-classes nil))

(local
 (defthm ex-f-derivative
   (implies (and (ex-near x) (realp eps) (< 0 eps))
            (and (realp (ex-f-derivative-delta x eps))
                 (< 0 (ex-f-derivative-delta x eps))
                 (implies (and (ex-near y) (not (equal y x))
                               (< (abs (- y x)) (ex-f-derivative-delta x eps)))
                          (< (abs (- (/ (- (ex-f y) (ex-f x)) (- y x))
                                     (ex-df x)))
                             eps))))
   :hints (("Goal" :use (ex-f-derivative-bound ex-f-derivative-delta-positive
                         ex-f-quotient)
            :in-theory (theory 'minimal-theory)))
   :rule-classes nil))

(local
 (defthm ex-g-derivative-bound
   (implies (and (ex-near x) (realp eps) (< 0 eps)
                 (ex-near y) (not (equal y x))
                 (< (abs (- y x)) (ex-g-derivative-delta x eps)))
            (and (realp x) (realp y)
                 (< (abs (* (- y x) 1)) eps)))
   :hints (("Goal" :use (near-bounds (:instance near-bounds (x y))
                         (:instance product-bound (u (- y x)) (k 1) (v 1)))
            :in-theory (disable abs ex-near)))
   :rule-classes nil))

(local
 (defthm ex-g-derivative-delta-positive
   (implies (and (realp eps) (< 0 eps))
            (and (realp (ex-g-derivative-delta x eps))
                 (< 0 (ex-g-derivative-delta x eps))))
   :rule-classes nil))

(local
 (defthm ex-g-derivative
   (implies (and (ex-near x) (realp eps) (< 0 eps))
            (and (realp (ex-g-derivative-delta x eps))
                 (< 0 (ex-g-derivative-delta x eps))
                 (implies (and (ex-near y) (not (equal y x))
                               (< (abs (- y x)) (ex-g-derivative-delta x eps)))
                          (< (abs (- (/ (- (ex-g y) (ex-g x)) (- y x))
                                     (ex-dg x)))
                             eps))))
   :hints (("Goal" :use (ex-g-derivative-bound ex-g-derivative-delta-positive
                         ex-g-quotient)
            :in-theory (theory 'minimal-theory)))
   :rule-classes nil))

(local
 (defthm ex-dg-nonzero
   (implies (ex-near x) (not (equal (ex-dg x) 0)))
   :hints (("Goal" :use (near-bounds) :in-theory (disable ex-near)))
   :rule-classes nil))

(local
 (defthm ex-interval
   (and (realp (ex-p)) (realp (ex-r)) (< 0 (ex-r)))
   :rule-classes nil))

; The quotient of the derivatives is 3x/2, which tends to 3/2.

(local
 (defthm ex-derivative-ratio-close
   (implies (and (ex-near x) (realp eps) (< 0 eps)
                 (< (abs (- x (ex-p))) (/ eps 2)))
            (< (abs (- (/ (ex-df x) (ex-dg x)) 3/2)) eps))
   :hints (("Goal" :use (near-bounds
                         (:instance product-bound (u (- x 1)) (k 2) (v 3/2)))
            :in-theory (disable abs ex-near)))
   :rule-classes nil))

(local
 (defthm ex-derivative-ratio-within-half
   (implies (and (realp eps) (< 0 eps))
            (ex-derivative-ratio-within 3/2 eps (/ eps 2)))
   :hints (("Goal"
            :use ((:instance ex-derivative-ratio-close
                             (x (ex-derivative-ratio-within-witness
                                 3/2 eps (/ eps 2)))))
            :in-theory (union-theories
                        '(ex-derivative-ratio-within ex-p commutativity-of-+
                          (:executable-counterpart unary--))
                        (theory 'minimal-theory))))
   :rule-classes nil))

(local
 (defthm half-positive
   (implies (and (realp eps) (< 0 eps))
            (and (realp (/ eps 2)) (< 0 (/ eps 2))))
   :rule-classes nil))

(defthm ex-derivative-ratio-limit
  (ex-derivative-ratio-tends-to 3/2)
  :hints (("Goal"
           :use ((:instance ex-derivative-ratio-within-half
                            (eps (ex-derivative-ratio-tends-to-witness 3/2)))
                 (:instance half-positive
                            (eps (ex-derivative-ratio-tends-to-witness 3/2)))
                 (:instance ex-derivative-ratio-has-delta-suff
                            (l 3/2)
                            (eps (ex-derivative-ratio-tends-to-witness 3/2))
                            (delta (/ (ex-derivative-ratio-tends-to-witness 3/2)
                                      2))))
           :in-theory (union-theories '(ex-derivative-ratio-tends-to)
                                      (theory 'minimal-theory))))
  :rule-classes nil)

; ---------------------------------------------------------------------------
; L'Hopital's rule applied
; ---------------------------------------------------------------------------

(local
 (defun mentions (fn tree)
   (if (atom tree)
       (equal fn tree)
     (or (mentions fn (car tree)) (mentions fn (cdr tree))))))

(defthm lhopital-instance
  (implies (ex-derivative-ratio-tends-to l)
           (ex-ratio-tends-to l))
  :hints (("Goal"
           :use ((:functional-instance
                  lhopital-two-sided
                  (tw-f ex-f)
                  (tw-g ex-g)
                  (tw-df ex-df)
                  (tw-dg ex-dg)
                  (tw-p ex-p)
                  (tw-r ex-r)
                  (tw-near ex-near)
                  (tw-f-limit-delta ex-f-limit-delta)
                  (tw-g-limit-delta ex-g-limit-delta)
                  (tw-f-derivative-delta ex-f-derivative-delta)
                  (tw-g-derivative-delta ex-g-derivative-delta)
                  (tw-derivative-ratio-within ex-derivative-ratio-within)
                  (tw-derivative-ratio-within-witness
                   ex-derivative-ratio-within-witness)
                  (tw-derivative-ratio-has-delta ex-derivative-ratio-has-delta)
                  (tw-derivative-ratio-has-delta-witness
                   ex-derivative-ratio-has-delta-witness)
                  (tw-derivative-ratio-tends-to ex-derivative-ratio-tends-to)
                  (tw-derivative-ratio-tends-to-witness
                   ex-derivative-ratio-tends-to-witness)
                  (tw-ratio-within ex-ratio-within)
                  (tw-ratio-within-witness
                   ex-ratio-within-witness)
                  (tw-ratio-has-delta ex-ratio-has-delta)
                  (tw-ratio-has-delta-witness
                   ex-ratio-has-delta-witness)
                  (tw-ratio-tends-to ex-ratio-tends-to)
                  (tw-ratio-tends-to-witness
                   ex-ratio-tends-to-witness)))
           :in-theory (theory 'minimal-theory))
          (cond
           ((mentions 'ex-derivative-ratio-tends-to-witness clause)
            '(:in-theory (union-theories '(ex-derivative-ratio-tends-to
                                            (:type-prescription ex-derivative-ratio-has-delta))
                                         (theory 'minimal-theory))))
           ((mentions 'ex-derivative-ratio-tends-to clause)
            '(:use (ex-derivative-ratio-tends-to-necc)
              :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-ratio-tends-to-witness clause)
            '(:in-theory (union-theories '(ex-ratio-tends-to
                                            (:type-prescription ex-ratio-has-delta))
                                         (theory 'minimal-theory))))
           ((mentions 'ex-ratio-tends-to clause)
            '(:use (ex-ratio-tends-to-necc)
              :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-derivative-ratio-has-delta-witness clause)
            '(:in-theory (union-theories '(ex-derivative-ratio-has-delta
                                            (:type-prescription ex-derivative-ratio-within))
                                         (theory 'minimal-theory))))
           ((mentions 'ex-derivative-ratio-has-delta clause)
            '(:use (ex-derivative-ratio-has-delta-suff)
              :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-ratio-has-delta-witness clause)
            '(:in-theory (union-theories '(ex-ratio-has-delta
                                            (:type-prescription ex-ratio-within))
                                         (theory 'minimal-theory))))
           ((mentions 'ex-ratio-has-delta clause)
            '(:use (ex-ratio-has-delta-suff)
              :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-derivative-ratio-within-witness clause)
            '(:in-theory (union-theories '(ex-derivative-ratio-within ex-p
                                            (:executable-counterpart unary--))
                                         (theory 'minimal-theory))))
           ((mentions 'ex-derivative-ratio-within clause)
            '(:use (ex-derivative-ratio-within-necc)
              :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-ratio-within-witness clause)
            '(:in-theory (union-theories '(ex-ratio-within ex-p
                                            (:executable-counterpart unary--))
                                         (theory 'minimal-theory))))
           ((mentions 'ex-ratio-within clause)
            '(:use (ex-ratio-within-necc)
              :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-f-derivative-delta clause)
            '(:use (ex-f-derivative) :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-f-limit-delta clause)
            '(:use (ex-f-limit) :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-g-derivative-delta clause)
            '(:use (ex-g-derivative) :in-theory (theory 'minimal-theory)))
           ((mentions 'ex-g-limit-delta clause)
            '(:use (ex-g-limit) :in-theory (theory 'minimal-theory)))
           (t '(:use (ex-interval ex-real-values ex-dg-nonzero)
                :in-theory (union-theories '(ex-near ex-p ex-r
                                             (:executable-counterpart unary--))
                                           (theory 'minimal-theory))))))
  :rule-classes nil)

(defthm example-limit
  (ex-ratio-tends-to 3/2)
  :hints (("Goal" :use (ex-derivative-ratio-limit
                        (:instance lhopital-instance (l 3/2)))
           :in-theory (theory 'minimal-theory)))
  :rule-classes nil)
