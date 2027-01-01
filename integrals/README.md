# Definite integrals with parameters for ACL2(r)

One notion of integral, `integral-is`, and a command, `defintegral`, that states and proves
definite integrals whose formula, ends and value may contain real parameters.

```lisp
(defintegral cosine-of-multiple
  :term (acl2-cosine (* w x))
  :antiderivative (/ (acl2-sine (* w x)) w)
  :params (a b w) :where (not (equal w 0)) :from a :to b
  :value (/ (- (acl2-sine (* w b)) (acl2-sine (* w a))) w))
```

proves that the integral of cos(wx) from a to b is (sin wb - sin wa)/w, for all real a, b and w
with w not 0. The user gives the function, an antiderivative, the ends and the value. ACL2(r)
checks everything else, including that the function is continuous from one end to the other.

This work was done with AI: the books were written by Claude, at Pablo Cayuela's request, and
checked by ACL2(r) 8.7. There is no `skip-proofs`, `defaxiom` or trust tag. No person has checked
the proofs line by line.

## The definition

`(integral-is e v a b i env)` says that the integral of the formula `e`, in the variable `v`, from
`a` to `b`, is the real number `i`. The parameters have the values in `env`.

It is the classical Riemann integral: for every real eps > 0 there is a real delta > 0 such that
every Riemann sum over a partition of [a,b] with pieces shorter than delta, whatever the point
chosen in each piece, is closer than eps to i. When b < a it is the opposite of the integral from b
to a. Infinitesimals appear only inside the proofs, not in the definition.

Three facts help to trust the definition:

- `integral-unique`: a formula has at most one integral between two points. The proof builds
  partitions as fine as needed, so the definition is not empty.
- `integral-statements.lisp` writes two results as explicit sums of ACL2 functions with epsilon and
  delta, without `integral-is` or quoted formulas, except in the definition of delta.
- `agreement.lisp` relates it to the community books. There, `rcfn` is any real function that is
  continuous on an interval, and `int-rcfn` is the standard part of a Riemann sum with infinitely
  many pieces. If `rcfn` has the values of a formula from a to b, and a and b are different, both
  integrals are the same number (`agrees-with-int-rcfn`).

## defintegral

| Argument | Meaning |
|---|---|
| `:term` | the function to integrate |
| `:antiderivative` | a function whose derivative is `:term` between the ends |
| `:params`, `:where` | real parameters, and a condition on them |
| `:var` | the variable (`x`) |
| `:from`, `:to`, `:value` | the ends, in any order, and the value |
| `:domain-hints`, `:derivative-hints`, `:value-hints` | hints for the three pending facts |

The command computes the derivative and reduces the integral to three facts about real numbers:

1. **Domain.** At every x from one end to the other, ends included, neither formula divides by 0,
   logarithms are of positive numbers, and square roots are not of negative numbers.
2. **Derivative.** Strictly between the ends, the derivative of `:antiderivative` equals `:term`,
   and its square roots are of positive numbers.
3. **Value.** The difference of the values of `:antiderivative` at the ends is `:value`.

ACL2 proves them for all values of the parameters, in the theory in use, so include an arithmetic
library first. If it cannot, the command stops, prints the fact and leaves no theorem.

Formulas are made of rational numbers, variables, `+ - * /`, constant natural powers, `acl2-sine`,
`acl2-cosine`, `acl2-exp`, `real-ln` and `real-sqrt`. The last two are in `../limits`, and are equal
to the community books' `acl2-ln` for x > 0 and `acl2-sqrt` for x >= 0. The ends and the value can
be any ACL2 terms in the parameters, such as `(acl2-pi)`.

## Examples

`integral-examples.lisp` (11) and `trigonometric-examples.lisp` (4):

| Integral | Value | For |
|---|---|---|
| x^3, a to b | (b^4 - a^4)/4 | every real a and b |
| x^2, 1 to 0 | -1/3 | |
| cos(wx), a to b | (sin wb - sin wa)/w | w not 0 |
| e^(-kx), 0 to b | (1 - e^(-kb))/k | k not 0 |
| 1/x, a to b | ln b - ln a | a, b > 0 |
| 1/x^2, a to b | 1/a - 1/b | a and b of the same sign |
| ln x, a to b | (b ln b - b) - (a ln a - a) | a, b > 0 |
| sqrt(x), 0 to b | (2/3) b sqrt(b) | b >= 0 |
| x e^(-c x^2), 0 to b | (1 - e^(-c b^2))/(2c) | c not 0 |
| x/(x^2 + c^2), a to b | (ln(b^2 + c^2) - ln(a^2 + c^2))/2 | c not 0 |
| e^(-kx) sin(wx), 0 to b | (w - e^(-kb)(k sin wb + w cos wb))/(k^2 + w^2) | k^2 + w^2 not 0 |
| sin x, 0 to pi | 2 | |
| cos(wx)^2, a to b | (b - a)/2 + (sin 2wb - sin 2wa)/(4w) | w not 0 |
| cos x, c - h to c + h | 2 sin h cos c | every real c and h |
| cos(x - m) cos(x - n), 0 to 2 pi | pi cos(n - m) | every real m and n |

Ten of them need no hints or lemmas beyond the values of sine, cosine and exponential at 0. The others use a fact about square roots or sums of squares, or a trigonometric identity.

## What it refuses

`rejections.lsp` has 17 calls that must fail. Among them:

- 1/x^2 from -1 to 1 with value -2: the antiderivative -1/x gives -2, but there is a pole at 0;
- the same from a to b, without a condition that keeps 0 out;
- 1/x from 0 to b, and 1/(2 sqrt x) from 0 to 1, which are improper integrals;
- a wrong value, a wrong sign, and a wrong antiderivative that gives the right value;
- cos(wx) without the condition that w is not 0.

`check-rejections.sh` runs them, and checks that no theorem is left behind.

A refusal does not prove that the integral is false. It means that one of the three facts was not
proved, and the message shows which one.

## How it works

| Book | Content |
|---|---|
| `integral.lisp` | The definition, uniqueness, and the exchange of the ends |
| `continuity.lisp` | Every safe formula is continuous; a continuous formula is uniformly continuous on [a,b] |
| `derivative.lisp`, `derivative-rules.lisp` | `ix-deriv`, the derivative as a formula, and its proof by induction for every formula, with quotients, logarithms and square roots |
| `ftc.lisp` | The mean value theorem for formulas, and the second fundamental theorem of calculus (`integral-by-antiderivative`) |
| `defintegral.lisp` | The command |

The theorem `integral-by-antiderivative` is proved once, for every formula, every variable and every
value of the parameters. Each use only applies it with `:use`, so it needs no functional instance.
The macro chooses the events and writes the messages. It proves nothing: ACL2 proves each event.

The proofs use `defthm-std`, which has a known soundness bug in ACL2(r) 8.7 (see the main README).
There are five uses: `standard-delta`, `standard-value` and
`uniformly-continuous` in `continuity.lisp`, and `standard-sums-delta` and
`agrees-with-strict-int-rcfn` in `agreement.lisp`. Their statements use only functions and the
macros `and` and `<=`, so they do not appear to be affected.

## Limitations

- The user supplies the antiderivative. There is no search for one.
- No improper integrals: the function must be continuous on the whole closed interval. Infinite ends
  are not possible.
- No functions with jumps, and no absolute value or definitions by cases. An integral can't yet be
  split at a point or combined with others by sum or comparison rules.
- No inverse trigonometric functions, so 1/(1 + x^2) is out of reach. No real or symbolic exponents:
  x^n works for each given n, not for every n at once.
- It does not apply to an unknown function f. The formula has to be given.

## Compared with Lean

No Lean version of these examples was written, and the comparison is from general knowledge of
Mathlib.

- Mathlib's interval integral is based on the Lebesgue integral, and its theorems hold for any
  function that meets their hypotheses, not for a class of formulas. This is far more general.
- Mathlib has sum, splitting, substitution, integration by parts, comparison and improper integrals
  as theorems, and a large collection of evaluated integrals. Here there is one rule.
- In both, an integral by antiderivative needs the derivative and the integrability of the function.
  In Mathlib the user usually proves them with library lemmas and tactics. Here the command computes
  the derivative and reduces everything to three facts about real numbers, which ACL2 often proves
  without help, as long as the formula is in the class.

## Prior work

- `nonstd/integrals/ftc-2` in the community books: the same theorem for a constrained function. Each
  integral needs its own functional instance, with proofs of the derivative and of continuity.
- Chau, Kaufmann and Hunt, "Fourier Series Formalization in ACL2(r)" (ACL2 Workshop 2015), apply
  that theorem in a semi-automatic way, with the antiderivative given by the user, and describe how
  they deal with free parameters.
- `nonstd/workshops/2011/reid-gamboa-differentiator`: an automatic differentiator.
- Pablo Cayuela's `ftc2` branches for the rectifier and motor models, which use the community
  theorem with constrained constants as parameters. The pulse and two-winding examples above are
  integrals of the same kind, stated again here with this command.

A text search of the community books for a command that proves definite integrals found none. One
under an unrelated name could have been missed.

## Certification

ACL2(r) 8.7 on SBCL 2.2.9. Certify `nonstd/integrals/continuous-function` in the community books,
then `../lhopital`, `../lhopital-tool`, `../limits`, and at least `cauchy`, `tends-exponential` and
`tends-logarithm` in `../limits-infinity`. Then run

```
ACL2R=/path/to/saved_acl2r ./certify-all.sh
```

which also runs the rejections. `attempts.log` lists the attempts made while writing the books,
including the failed ones, and ends with the final certification.
