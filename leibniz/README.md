# Leibniz's series for pi in ACL2(r)

Number 26 of Freek Wiedijk's "Formalizing 100 Theorems" list:
1 - 1/3 + 1/5 - 1/7 + ... = pi/4.

Status: proved. Certified with ACL2(r) 8.7 (tag 8.7, commit bc6f4f4) on
SBCL 2.2.9. No skip-proofs, defaxiom, trust tags or :program mode.

| Book | Contents | Attempts |
|---|---|---|
| partial-sums.lisp | Algebra of the partial sums on [0,1], for every n | 3 (1 OK) |
| leibniz.lisp | Tangent, limit, main theorems | 4 (1 OK) |

Two more attempts certify clean copies of both. All nine are in attempts.log.
After a failed attempt the rest of the file is also loaded, to list every
failing event at once; that load is not counted apart.

## Statements

    (defun leibniz-sum (n)
      (if (zp n) 0
        (+ (leibniz-sum (- n 1)) (/ (expt -1 (- n 1)) (- (* 2 n) 1)))))

- **leibniz-error-bound:** for every natural n,
  `(<= (abs (- (leibniz-sum n) (* 1/4 (acl2-pi)))) (/ (+ (* 2 n) 1)))`
- **leibniz-series-converges:** for every real eps > 0 there is a natural n0
  such that `(< (abs (- (leibniz-sum n) (* 1/4 (acl2-pi)))) eps)` for every
  integer n >= n0
- **leibniz-sum-i-close:** for natural i-large n, `(leibniz-sum n)` is i-close to
  `(* 1/4 (acl2-pi))`

`(acl2-pi)` is the constant of nonstd/nsa/trig, defined as twice the zero of the
cosine found by bisection in [0,2]. The first two statements are classical.

## Proof

The proof uses no arctangent, integral, mean value theorem or alternating series
book. It cuts [0, pi/4] into m equal steps h and works with t_k = tan(k h).

1. Addition formula: t_(k+1) - t_k = tan(h) (1 + t_k t_(k+1)).
2. Algebra (arctan-sum-step): from t_k to t_(k+1) the partial sum of the
   arctangent series grows by tan(h), with an error of at most the growth of
   x^(2n+1)/(2n+1) plus 2(n^2+1) tan(h) (t_(k+1) - t_k).
3. Adding the m steps (finite-estimate), for all naturals n and m > 0:
   |leibniz-sum(n) - m tan(pi/4m)| <= 1/(2n+1) + 2(n^2+1) tan(pi/4m).
4. For standard n and i-large m, m tan(pi/4m) is i-close to pi/4 and tan(pi/4m)
   is infinitesimal. The only derivative used is that of the sine at 0.
5. defthm-std extends the bound from standard n to every n.

The known difficulty in ACL2(r) is an integrand or function that depends on n:
a functional instance about non-classical notions cannot mention an extra free
variable, and induction on n does not mix with i-close. Steps 1 to 3 avoid it,
because all the inductions are on classical formulas.

## Comparison with Lean

Mathlib has the series as `Real.tendsto_sum_pi_div_four`, in
Mathlib/Analysis/Real/Pi/Leibniz.lean (read on the master branch, 2026-12-31):

    theorem tendsto_sum_pi_div_four :
        Tendsto (fun k => ∑ i ∈ range k, (-1 : ℝ) ^ i / (2 * i + 1)) atTop (𝓝 (π / 4))

- **Same series, same limit:** the partial sums are equal term by term.
  leibniz-series-converges is that limit with epsilon written out. This was
  compared by reading; there is no formal link between the two systems.
- **Only here:** the error bound 1/(2n+1) for every n. That file does not state
  one. Whether Mathlib has it elsewhere was not checked.
- **Only there:** the proof goes through Abel's limit theorem and the arctangent
  series for |x| < 1, both general results. Here only the value at 1 is stated.

## What was looked for first

On 2026-12-31 a search for "leibniz" in the ACL2 sources found the series only as
an open entry of books/doc/100-theorems.lisp. The nonstd books of release 8.7
do not contain it by name. A web search found it in Mizar and Lean, not in ACL2.
Wiedijk's own page could not be opened from this session. A proof published
elsewhere under another name cannot be ruled out.

## Building

    apt-get install sbcl
    # unpack the ACL2 8.7 sources, with the community books, into acl2/
    cd acl2 && make LISP=sbcl ACL2_REAL=r
    cd books && build/cert.pl -j4 --acl2 ../saved_acl2r \
      nonstd/nsa/trig arithmetic/top arithmetic-5/top \
      nonstd/workshops/2011/reid-gamboa-differentiator/support/sin-cos-minimal

Then, in this folder, start saved_acl2r for each book, in this order:
`(certify-book "partial-sums" ?)` and `(certify-book "leibniz" ?)`.

## Times (UTC, 2026-12-31)

| Stage | Start | End |
|---|---|---|
| Setup: SBCL, ACL2(r) build, community books | 05:39:15 | 05:43:02 |
| Proof work, from choosing the route to the first full success | 05:41:53 | 05:48:00 |
| Certification of clean copies | 05:48:08 | 05:49:01 |

The first two overlap: the books were certified while the route was chosen.
