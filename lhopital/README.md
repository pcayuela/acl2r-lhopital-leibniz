# L'Hôpital's rule in ACL2(r)

A proof of L'Hôpital's rule for the 0/0 form at a finite point. This is number 64 in Freek Wiedijk's list of 100 theorems.

All four books certify with no `skip-proofs`, `defaxiom` or trust tags, and with no `:program` mode functions.

## What is proved

| Book | Content | Main theorems |
|---|---|---|
| `rolle.lisp` | Rolle's theorem for a function that is continuous on [a,b], differentiable only inside (a,b), and zero at both ends | `rolle` |
| `lhopital.lisp` | Cauchy's mean value theorem, and the rule as x tends to a from the right | `lh-cauchy-mean-value`, `lh-g-nonzero`, `lhopital-right`, `lhopital-right-infinite` |
| `lhopital-two-sided.lisp` | The rule as x tends to p from both sides | `tw-g-nonzero`, `lhopital-two-sided`, `lhopital-two-sided-infinite` |
| `example.lisp` | (x³ − 1)/(x² − 1) tends to 3/2 as x tends to 1 | `example-limit` |

### Statement, from the right

Let f and g be arbitrary functions with real values on an open interval (a,b). Assume that:

- f and g have derivatives f' and g' at every point of (a,b);
- f(x) and g(x) tend to 0 as x tends to a from the right;
- g' is never 0 in (a,b).

Then, for any l:

- if f'(x)/g'(x) tends to l as x tends to a from the right, so does f(x)/g(x);
- the same holds with +∞ or −∞ in place of l.

The two-sided book has the same statement on 0 < |x − p| < r.

Nothing is assumed about the values of f, g, f' or g' at the limit point. That g is never 0 near the point is proved, not assumed. The books also prove that the delta that works for f'/g' works for f/g.

### Scope

| Form | Covered |
|---|---|
| 0/0 at a finite point, from the right | yes |
| 0/0 at a finite point, two-sided | yes |
| The quotient tends to a finite limit, +∞ or −∞ | yes |
| 0/0 at a finite point, from the left only | not stated as a theorem of its own; it follows by applying the right-hand rule to f(−x) and g(−x) |
| 0/0 as x tends to +∞ or −∞ | no |
| ∞/∞ | no |

## Which notion of limit

Every hypothesis and conclusion about limits and derivatives in `lhopital.lisp` and `lhopital-two-sided.lisp` is the classical epsilon-delta one. Non-standard analysis appears only inside the proofs, so a user of these two books never meets an infinitesimal. The exception is `rolle.lisp`, an auxiliary book whose hypotheses are written with infinitesimals.

In the conclusions, epsilon and delta are quantified with `defun-sk`. In the hypotheses, delta is given by a function. For example, `lh-f-limit-delta` returns, for each positive eps, a delta that works. This loses no generality for a given function: when delta is only known to exist, the witness function of a `defun-sk` can play that role.

## How to use it on other functions

1. Define f, g, their derivatives, the point, the radius, and a delta function for each limit and derivative.
2. Prove the constraints listed in the `encapsulate` form.
3. Define copies of the quantified notions with `defun-sk`.
4. Apply `:functional-instance` to `lhopital-two-sided` or `lhopital-right`.

`example.lisp` does this in full and can be copied. It takes 439 lines, most of them for the delta functions and the functional instance.

## Proof outline

1. The extreme value theorem from `nonstd/nsa/continuity` gives Rolle's theorem without derivatives at the endpoints.
2. Rolle applied to f(t)g(x) − g(t)f(x) on [a,x], with both functions taken as 0 at a, gives Cauchy's mean value theorem.
3. The same theorem with t − a in place of f gives g(x) ≠ 0.
4. Hence f(x)/g(x) = f'(c)/g'(c) for some c with a < c < x, and the limit follows.
5. The two-sided rule applies the one-sided rule to f(p + x) and f(p − x).

## What was already there

A search by name in `nonstd`, `projects`, `workshops` and `kestrel` of the ACL2 8.7 community books found no L'Hôpital's rule and no Cauchy mean value theorem. An equivalent under an unrelated name could have been missed.

`nonstd/nsa/derivatives.lisp` has Rolle's theorem and the mean value theorem, but both need derivatives at the endpoints. That is too strong here, since f and g need not have derivatives at the limit point. For this reason `rolle.lisp` proves the version that is needed.

## Comparison with Lean's Mathlib

Compared with `Mathlib/Analysis/Calculus/LHopital.lean` at commit `36604be` (2026-12-31).

| | These books | Mathlib |
|---|---|---|
| 0/0 at a finite point, from the right and two-sided | yes | yes |
| From the left, stated separately | no | yes |
| x tends to +∞ or −∞ | no | yes |
| Limit of the quotient | finite, +∞ or −∞, in two theorems | any filter, in one theorem |
| ∞/∞ | no | no |
| g ≠ 0 near the point | proved | proved |
| Restricting to a convex set | no | yes |
| Hypotheses required on a stated interval or only near the point | on a stated interval | both versions |

The right-hand theorem here matches `HasDerivAt.lhopital_zero_right_on_Ioo` in its hypotheses. Mathlib's conclusion is more general because the limit may be any filter.

The main difference is in use. In Lean, a theorem quantifies over functions, so applying it means supplying f and g. The logic of ACL2(r) is first order, so each application needs a functional instance and its own copies of the quantified definitions.

## How to certify

These books need ACL2(r), not plain ACL2. They were checked with ACL2 8.7 (commit `bc6f4f4`) on SBCL 2.2.9.

```
make LISP=sbcl ACL2_REAL=r
ACL2R=/path/to/saved_acl2r bash certify-all.sh
```

The community books `nonstd/nsa/continuity` and `arithmetic-5/top` must be certified first with the same executable.

## Record of the work

| | |
|---|---|
| Setup: building ACL2(r) and certifying the library books | about 4 minutes |
| Proofs, all four books | about 18 minutes |
| Certification attempts | 24, of a limit of 25 |

`attempts.log` lists every attempt: 4 for Rolle, 8 for the one-sided rule, 6 for the two-sided rule and 6 for the example. Two further runs loaded a book without certifying it, to look at a failing goal and to try the example before its last attempt. They are not in the log. After attempt 24 the finished books were certified again from clean copies, with no changes to them, once by hand and once with `certify-all.sh`.
