# apply-lhopital: using L'Hôpital's rule in ACL2(r)

`apply-lhopital` takes two concrete functions, a point and a limit, and proves the limit of their quotient with the L'Hôpital books in `../lhopital`. This is the second version. It covers functions built from polynomials, sine, cosine and exponential with sums, products, quotients and compositions.

```lisp
(include-book "lhopital-tool")

(apply-lhopital sine-over-x
  :f (acl2-sine x)
  :g x
  :at 0
  :limit 1)

(apply-lhopital example-limit
  :f (- (* x x x) 1)
  :g (- (* x x) 1)
  :at 1
  :limit 3/2)
```

The first call proves that sin(x)/x tends to 1 as x tends to 0. The second proves that (x³ − 1)/(x² − 1) tends to 3/2 as x tends to 1, which takes 439 lines by hand in `../lhopital/example.lisp`.

`acl2-sine`, `acl2-cosine`, `acl2-exp` and `acl2-tangent` are the functions of the community books `nonstd/nsa/exp` and `nonstd/nsa/trig`.

## What a call produces

Three definitions and one theorem. For the first call above:

```lisp
(defun-sk sine-over-x-within (l eps delta)
  (forall (x)
          (implies (and (realp x) (not (equal x 0)) (< (abs (- x 0)) delta))
                   (< (abs (- (/ (acl2-sine x) x) l)) eps))))

(defun-sk sine-over-x-has-delta (l eps)
  (exists (delta)
          (and (realp delta) (< 0 delta) (sine-over-x-within l eps delta))))

(defun-sk sine-over-x-tends-to (l)
  (forall (eps)
          (implies (and (realp eps) (< 0 eps)) (sine-over-x-has-delta l eps))))

(defthm sine-over-x (sine-over-x-tends-to 1) :rule-classes nil)
```

This is the classical epsilon-delta limit, with the functions as the user wrote them and no hypotheses. `statement-check.lisp` proves that the theorem generated for (x³ − 1)/(x² − 1) implies the one proved by hand in `../lhopital/example.lisp`.

## Arguments

| Argument | Meaning |
|---|---|
| name | Name of the theorem, and prefix of the definitions |
| `:f`, `:g` | Expressions in one variable |
| `:at` | The point, a rational number |
| `:limit` | The limit, an expression with no variable, such as `3/2` or `(acl2-exp 1)` |
| `:f-as`, `:g-as` | Optional. An expression within the scope of the tool that equals `:f` or `:g` for every real number |
| `:f-hints`, `:g-hints` | Optional. Hints for proving that equality |

Expressions may use rational numbers, one variable, `+`, `-`, `*`, `/`, `expt` with a constant natural exponent, `acl2-sine`, `acl2-cosine`, `acl2-exp`, `let`, and non-recursive functions defined with those operations, such as `acl2-tangent`.

When `:f` is something else, such as a recursive function, the user gives an equal expression in `:f-as`. If ACL2 cannot prove the equality, the call stops and prints it as the pending lemma. `with-pending-lemma` in `examples.lisp` shows a case that succeeds.

## Which points are possible

The point must be a rational number. The tool must also know the exact values of f, g and their derivatives there:

- polynomials: at any rational point;
- the exponential: where its argument is rational. Values are kept as sums of terms c·eᵠ, with c and q rational. So (eˣ − e)/(x − 1) tends to e at 1;
- sine and cosine: only where their argument is 0. So sin(x − 2)/(x² − 4) at 2 works, but (sin x − sin 1)/(x − 1) at 1 does not, and neither does any point that is a multiple of π.

## Scope and limits

Covered:

- 0/0 at a finite rational point, from both sides, with a finite limit;
- cases where the derivatives are also 0/0: the rule is applied as many times as needed, up to 8 times when there is sine, cosine or exponential, and without a fixed bound for quotients of polynomials;
- g' equal to 0 at other points, however close: the proof finds a small enough interval.

Not covered:

- logarithm, square root, inverse trigonometric functions and real powers;
- irrational points, symbolic parameters such as (xⁿ − 1)/(x − 1) for any n, and irrational constants other than values of the exponential at rational numbers;
- infinite limits, one-sided limits, x tending to infinity, and ∞/∞;
- expressions that divide by 0 at the point itself, even when the singularity can be removed;
- sine, cosine or exponential of an expression that divides by the variable, such as sin(1/x) or e^(1/(1 + x)).

A rejected call says one of two things:

- **A fact does not hold.** The limit is another one, the quotient is not 0/0, or it has no finite limit.
- **The tool cannot decide.** The call may be right. The message names the pending fact: a value that the tool does not know, a sum whose sign it cannot tell (it accepts a sum of terms c·eᵠ as nonzero only when all the coefficients have the same sign, so it cannot tell that e − 2 is not 0), or a function g whose first 8 derivatives are all 0 or unknown.

There is no argument for proving such a pending fact by hand; that would be a further step.

As everywhere in ACL2, dividing by 0 gives 0. The theorem `rx-limit` also proves that g is not 0 near the point, but the generated theorem does not state it.

## How it works

The tool does not generate a proof about each function. The facts are proved once, for every expression of a class that is closed under derivatives, and each call evaluates a check.

| Book | Content |
|---|---|
| `polynomials.lisp` | Polynomials as lists of real coefficients, with explicit bounds |
| `mean-value.lisp` | From a derivative stated with infinitesimals at standard points to the epsilon-delta derivative at every real point, and to the mean value theorem |
| `elementary.lisp` | The mean value theorem applied to sine, cosine and exponential: explicit bounds for the slope of a chord and for its distance to the derivative |
| `smooth.lisp` | The class of expressions, its derivative function, and the proof by induction that every expression is continuous and differentiable, with explicit deltas |
| `smooth-limits.lisp` | The rule for arbitrary expressions, by functional instance of `tw-g-nonzero` and `tw-ratio-within-same-delta`, and the rule applied k times (`sm-limit`) |
| `expressions.lisp` | From ACL2 expressions to quotients of expressions of the class, exact values at a point, and the final theorem (`rx-limit`) |
| `lhopital-tool.lisp` | The macro |

The main step is in `smooth.lisp`. For each expression e and point a, the slope q(y) of the chord satisfies, when |y − a| ≤ 1:

- e(y) − e(a) = (y − a) q(y);
- |q(y)| ≤ B;
- |q(y) − e'(a)| ≤ C |y − a|.

B and C are computed by recursion on e. The deltas are min(1, ε/(1 + B)) and min(1, ε/(1 + C)).

That g' is not 0 near the point is not checked by looking at an interval. After k steps the k-th derivative of g is not 0 at the point. By continuity it is not 0 nearby, and the theorem `tw-g-nonzero` carries that back to each lower derivative.

When f and g are quotients A/B and C/D, the rule is applied to AD and BC, whose quotient is the same near the point.

### Soundness

- There are no `skip-proofs`, `defaxiom` or trust tags in any book. Certification forbids them, also in the books that are included.
- The macro uses `:program` mode functions to choose the events and to write the messages. They prove nothing: ACL2 proves every generated event. Cases 22 and 23 of the rejections skip the macro's own checks and send the events for a wrong limit directly to ACL2, which does not prove them.

## Tests

`examples.lisp` has 10 calls without sine or exponential:

| Call | Quotient | Point | Limit |
|---|---|---|---|
| `cubic-over-quadratic` | (x³ − 1)/(x² − 1) | 1 | 3/2 |
| `negative-point` | (x³ + 8)/(x² − 4) | −2 | −3 |
| `rational-data` | (2x²/3 − 5x/6 + 1/4)/(7x/2 − 7/4) | 1/2 | −1/21 |
| `degree-twenty` | (x²⁰ − 1)/(x¹² − 1) | 1 | 5/3 |
| `rule-three-times` | (x − 2)³(x + 1)/(6(x − 2)³) | 2 | 1/2 |
| `limit-zero` | x⁵/(x³ + 4x²) | 0 | 0 |
| `nearby-critical-point` | (x − 1)/((x − 1)(x − 11/10)) | 1 | −10 |
| `quotients` | (1/x − 1)/(x/(x + 1) − 1/2) | 1 | −4 |
| `user-functions` | (s³ − 27)/(s² − 9), through two user functions | 3 | 9/2 |
| `with-pending-lemma` | (x³ + x² + x − 3)/(x − 1), with f recursive | 1 | 6 |

`examples-transcendental.lisp` has 17:

| Call | Quotient | Point | Limit |
|---|---|---|---|
| `sine-over-x` | sin x / x | 0 | 1 |
| `exp-minus-1-over-x` | (eˣ − 1)/x | 0 | 1 |
| `one-minus-cosine` | (1 − cos x)/x² | 0 | 1/2 |
| `x-minus-sine` | (x − sin x)/x³ | 0 | 1/6 |
| `sine-minus-x-cosine` | (sin x − x cos x)/x³ | 0 | 1/3 |
| `sine-over-exp` | sin 3x / (e²ˣ − 1) | 0 | 3/2 |
| `exp-difference-over-sine` | (eˣ − e⁻ˣ)/sin x | 0 | 2 |
| `x-sine-over-one-minus-cosine` | x sin x / (1 − cos x) | 0 | 2 |
| `exp-of-sine` | (exp(sin x) − 1)/x | 0 | 1 |
| `exp-of-square-minus-cosine` | (exp(x²) − cos x)/x² | 0 | 3/2 |
| `tangent-over-x` | tan x / x | 0 | 1 |
| `logistic` | (1/(1 + eˣ) − 1/2)/x | 0 | −1/4 |
| `exp-at-1` | (eˣ − e)/(x − 1) | 1 | e |
| `sine-at-2` | sin(x − 2)/(x² − 4) | 2 | 1/4 |
| `two-exponentials-at-1` | (e²ˣ − e²)/(eˣ − e) | 1 | 2e |
| `sine-squared` | (sin² x − x²)/x⁴ | 0 | −1/3 |
| `mixture` | (sin(sin x) − x)/(eˣ(tan x − x)) | 0 | −1 |

`rejections.lsp` has 23 calls that must fail, and a last check that they leave nothing defined. `check-rejections.sh` compares each message with the expected one. In cases 18 and 21 the given limit is right and the tool cannot decide; they are there to show where it stops.

## Measure

| | By hand | With the tool |
|---|---|---|
| (x³ − 1)/(x² − 1), whole file | 439 lines | 7 lines, of which the call is 5 |
| Certification of that file | 1.2 s | 0.9 s, measured with the first version |
| sin x / x, whole file | not written | 7 lines, 0.8 s |

These files rest on 3,635 lines in seven books, written once, besides the L'Hôpital books. Certifying the seven takes about 30 seconds. The first version, for quotients of polynomials only, had 1,366 lines in four books. Its book `polynomial-limits.lisp` is replaced by `smooth-limits.lisp`, and the same path now serves both kinds of functions.

## What still separates this from Lean

- In Lean, Mathlib's theorem applies to any functions, and derivative and limit facts exist for many more of them, such as logarithm and real powers. Adding a function here means proving bounds like those in `elementary.lisp` and extending five recursive functions and their proofs.
- In Lean the point, the limit and the coefficients can be variables. Here they must be concrete, because the check is an evaluation.
- In Lean the user can prove by hand whatever automation does not. Here, when the tool cannot decide a value, there is no place yet to supply it.
- In Lean the result is a statement about the library's own notion of limit, which other theorems use. Here each call defines its own copy of the limit, so combining two results still needs a proof by hand, as in `statement-check.lisp`.
- Within its scope the tool does more of the work: the user does not supply derivatives, prove that g' is not 0, or say how many times to apply the rule. No Lean version of these examples was written, so there is no line count to compare.

## Prior work

- **`nonstd/nsa/trig`, `nonstd/nsa/exp`** and related books: definitions of the functions, addition formulas, sin² + cos² = 1, and real values.
- **`nonstd/workshops/2011/reid-gamboa-differentiator`** (Reid and Gamboa): the derivatives of sine, cosine and exponential used here, from `sin-cos-minimal` and `exp-minimal`, and the monotonicity of the exponential, from `exp-properties`. They are stated with infinitesimals at standard points. `mean-value.lisp` turns them into epsilon-delta facts. The automatic differentiator itself, `defderivative`, is not called directly, because it works on one expression at a time and gives no deltas.
- **`nonstd/polynomials/polynomial-calculus.lisp`**: also has polynomials as coefficient lists, with a classical derivative whose delta is only known to exist.
- **`nonstd/nsa/derivatives.lisp`** has a mean value theorem for a fixed interval. The one in `mean-value.lisp` comes from `../lhopital/lhopital.lisp` instead, because it was simpler to instantiate for arbitrary endpoints.
- A text search of `nonstd`, `projects`, `workshops` and `kestrel` for "hopital" found nothing. A tool under an unrelated name could have been missed.

## How to certify

ACL2(r) is needed, not plain ACL2. Checked with ACL2 8.7 (tag `8.7`, commit `bc6f4f4`) on SBCL 2.2.9. The development version of 30 December 2026 did not build on that SBCL.

```
make LISP=sbcl ACL2_REAL=r
cd books
make ACL2=/path/to/saved_acl2r \
  nonstd/nsa/continuity.cert arithmetic-5/top.cert nonstd/nsa/trig.cert \
  nonstd/workshops/2011/reid-gamboa-differentiator/support/sin-cos-minimal.cert \
  nonstd/workshops/2011/reid-gamboa-differentiator/support/exp-properties.cert
export ACL2R=/path/to/saved_acl2r
bash ../lhopital/certify-all.sh     # from this folder
bash certify-all.sh
```

`certify-all.sh` also runs the rejections. No `.cert` files are included, because they depend on the machine.

## Record of the work

| | First version | Sine, cosine and exponential |
|---|---|---|
| Certification attempts | 8, of which 2 failed | 15, of which 1 failed |
| Loads without certifying, to look at failures | 8 | 22 |
| From the first run to the last success | about 6 minutes | about 17 minutes |

The final certification of this folder from clean copies, with the rejections, takes 34 seconds. `attempts.log` and `loads.log` list every run except that one; the first version is attempts 1 to 8 and the first 8 loads.
