# acl2r-lhopital-leibniz

L'Hôpital's rule and Leibniz's series for π proved in ACL2(r), and tools that state and prove limits (one-sided, at infinity, with infinite values) and definite integrals, both with real parameters.

| Folder | Content |
|---|---|
| [`lhopital/`](lhopital/README.md) | L'Hôpital's rule for the 0/0 form at a finite point, from the right and from both sides, with a finite or infinite limit |
| [`leibniz/`](leibniz/README.md) | 1 − 1/3 + 1/5 − 1/7 + ... = π/4, with the error bound 1/(2n + 1) for every n |
| [`lhopital-tool/`](lhopital-tool/README.md) | `apply-lhopital`, a macro that proves the limit of f/g from f, g, the point and the limit |
| [`limits/`](limits/README.md) | One notion of finite two-sided limit with real parameters, its rules, and the command `deflimit`; also the real logarithm and square root |
| [`limits-infinity/`](limits-infinity/README.md) | One definition for limits at a point, from one side and at ±∞, with finite or infinite value; the algebra of limits, with exponential, logarithm, square root and composition; L'Hôpital's rule for 0/0 and ∞/∞; and the command `deftendsto` |
| [`integrals/`](integrals/README.md) | The Riemann integral of a formula with real parameters, the second fundamental theorem of calculus for every formula at once, and the command `defintegral` |

The two theorems are numbers 64 and 26 of Freek Wiedijk's list of 100 theorems. All limits and integrals in the main statements are the classical epsilon-delta ones. Non-standard analysis is used inside the proofs, and also in the auxiliary book `lhopital/rolle.lisp` in one extra corollary of the Leibniz book, and where the integral is compared with the one of the community books.

## Example

```lisp
(in-package "ACL2")
(include-book "lhopital-tool")

(apply-lhopital sine-over-x
  :f (acl2-sine x)
  :g x
  :at 0
  :limit 1)
```

ACL2(r) proves that sin(x)/x tends to 1 as x tends to 0. The user does not give derivatives or hints. The tool covers polynomials, sine, cosine and exponential, combined with sums, products, quotients and compositions, at rational points. Its README lists what it does not cover.

With parameters and infinities:

```lisp
(include-book "deftendsto")   ; in limits-infinity/
(local (include-book "arithmetic-5/top" :dir :system))

(deftendsto pole-right
  :term (/ (- x a)) :params (a) :at (:right a) :limit :inf)
```

ACL2(r) proves that 1/(x - a) tends to +∞ as x tends to a from the right, for every real a. The books also prove that x^n/e^x tends to 0 at +∞ for every natural n. With the logarithm, a substitution reduces the limit to one of the exponential:

```lisp
(deftendsto ln-over-x
  :term (/ (real-ln x) x) :at :inf :limit 0
  :substitute (w (real-ln x) :inf (/ w (acl2-exp w))) :lhopital 1)
```

ACL2(r) proves that ln(x)/x tends to 0 at +∞. The books also prove it for (ln x)^n/x, for every natural n. `real-ln` and `real-sqrt` are proved equal to the community books' `acl2-ln` for x > 0 and `acl2-sqrt` for x ≥ 0.

Definite integrals, from the function, an antiderivative and the ends:

```lisp
(include-book "defintegral")   ; in integrals/
(local (include-book "arithmetic-5/top" :dir :system))

(defintegral inverse-square
  :term (/ (* x x)) :antiderivative (- (/ x))
  :params (a b) :where (or (and (< 0 a) (< 0 b)) (and (< a 0) (< b 0)))
  :from a :to b
  :value (- (/ a) (/ b)))
```

ACL2(r) proves that the integral of 1/x^2 from a to b is 1/a - 1/b, for all real a and b of the same sign. The command refuses the same integral from -1 to 1, because of the pole at 0.

## Purpose

In Lean, a theorem quantifies over functions, so applying it means supplying them. The logic of ACL2(r) is first order, so each application needs a functional instance and its own copies of the quantified definitions. For L'Hôpital's rule that took 439 lines for one quotient of polynomials. This repository tests a way around that cost: prove the facts once for a whole class of expressions, and let each use evaluate a check.

## How to certify

ACL2(r) is needed, not plain ACL2. The books were certified with ACL2 8.7 on SBCL 2.2.9. The README of each folder lists the community books it needs.

```sh
export ACL2R=/path/to/saved_acl2r
bash lhopital/certify-all.sh
bash lhopital-tool/certify-all.sh        # needs lhopital first; also runs the rejections
bash limits/certify-all.sh                # needs the two above
bash limits-infinity/certify-all.sh       # needs limits
bash integrals/certify-all.sh             # needs limits-infinity; also runs the rejections
cd leibniz && bash run.sh partial-sums && bash run.sh leibniz
```

`run.sh` adds a line to `leibniz/attempts.log` each time.

There are no `skip-proofs`, `defaxiom` or trust tags in any book. The line that marks each file as AI-generated was added after certification; it is a comment.

## A known problem in ACL2(r) 8.7

ACL2(r) 8.7 has a soundness bug in `defthm-std`, the event that applies the transfer principle: it checks the translated formula but transforms the untranslated one, which matters for some macros. Ruben Gamboa has written a fix, not yet in the main branch on 30 December 2026.

These books use `defthm-std` 26 times. All of those statements were read, and they use only simple macros such as `and` and `<=`, so they do not appear to be affected. The community books they include were not reviewed for this, and nothing has been certified again with the fix.

## AI disclosure

The books, the scripts and the documentation were written by Claude, an AI model by Anthropic, at the request of Pablo Oscar Cayuela. No person has checked the proofs line by line. Only ACL2(r)'s certification counts as validation of the theorems.

## License

BSD 3-Clause, see [LICENSE](LICENSE).
