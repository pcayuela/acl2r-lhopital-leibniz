# Limits with infinities and sides for ACL2(r)

One definition of limit, `tends`, for every way of approaching a point and every kind of value,
rules that are proved once for all of them, and a command, `deftendsto`, that computes and
proves limits with real parameters.

```lisp
(deftendsto pole-right :term (/ (- x a)) :params (a) :at (:right a) :limit :inf)
```

proves that 1/(x - a) tends to +infinity when x tends to a from the right, for every real a.

This work was done with AI: the books were written by Claude, at Pablo Cayuela's request, and
checked by ACL2(r) 8.7. There is no `skip-proofs`, `defaxiom` or trust tag.

## The definition

A *place* is a real number `a` (from both sides), `(:right . a)`, `(:left . a)`, `:inf` or
`:-inf`. Each place has a neighbourhood for every real d > 0:

| Place | Neighbourhood |
|---|---|
| a | abs(x - a) < d |
| a from the right, from the left | a < x < a + d, a - d < x < a |
| +inf, -inf | x > 1/d, x < -1/d |

`(tends e v p l env)` says that for every neighbourhood of `l` there is one of `p`, without `p`
itself, that the expression `e` of the variable `v` sends into it. `env` has the values of the
parameters. Both `p` and `l` are places. So a value can also have a side: 1/x tends to 0 from
above at +inf, and that is what 1/0+ = +inf needs.

A smaller d gives a smaller neighbourhood at every place. That one fact is what lets each rule
have a single proof, with no split into the ways of approaching.

## The theorems

| Theorem | Content |
|---|---|
| `tends-when-lim`, `lim-when-tends` | `tends` agrees with `lim` of `../limits` when both places are real |
| `tends-from-side`, `tends-from-both-sides` | two-sided if and only if from both sides |
| `tends-sum`, `tends-product`, `tends-minus`, `tends-inverse` | the algebra, infinities included |
| `tends-shift`, `tends-scale` | a constant added or multiplied, keeping the side |
| `tends-power` | natural powers |
| `tends-function` | sine, cosine and exponential of a finite limit |
| `tends-exp-infinite` | e^x at +inf and -inf |
| `tends-power-exp` | x^n/e^x -> 0 at +inf, for every natural n |
| `sm-mean-value`, `cauchy` | mean value theorems for formulas that do not divide by the variable |
| `tends-ln`, `tends-sqrt` | logarithm and square root of a limit, at 0+ and +inf included |
| `tends-compose` | composition, when the inner limit is an infinity or has a side |
| `tends-congruence` | equal near the place, same limit |
| `tends-unique` | a limit is unique, up to its side |
| `tends-value-works` | the value computed from the parts is the limit |
| `tends-lhopital-infinite` | L'Hopital's rule when g tends to +inf or -inf |
| `tends-lhopital-zero` | the same for 0/0, when g is not 0 near the place |
| `tends-lhopital-side` | the same for 0/0 at a real point, from one side |
| `lh-value-works` | the value computed with k uses of the rule is the limit |

The three forms of L'Hopital's rule hold from one side, at +inf and at -inf, and the limit of
f'/g' may be finite or infinite. They ask that g' is not 0 near the place. In
`tends-lhopital-infinite` nothing is asked of f. The proof uses Cauchy's mean value theorem
between a moving point and a fixed one. A real point from both sides is covered by its two
sides.

The algebra is in four functions of `tends-rules.lisp`: `v-plus`, `v-times`, `v-minus` and
`v-inverse`. They give nil for inf - inf, 0 * inf and 1/0 with no side, and a rule applies only
when the value is not nil. For example inf + l = inf, inf * l has the sign of l if l is not 0,
1/inf = 0 and 1/0+ = inf.

## deftendsto

| Argument | Meaning |
|---|---|
| `:term` | the formula |
| `:params`, `:where` | real parameters, and a condition on them |
| `:var`, `:at`, `:limit` | the variable (`x`), the place (0) and the limit; `(:right a)` is a place |
| `:same-as`, `:within` | another formula with the same values, in the neighbourhood of that size (1) |
| `:lhopital` | a positive integer k: use L'Hopital's rule k times on the quotient `:term` |
| `:substitute` | `(w b q e)`: the term is `e` with `b` for `w`, and `b` tends to the place `q` |
| `:signs` | parameters whose sign matters to an intermediate value |
| `:hints` | for the pending fact; with `:same-as`, for the equality |

With `:lhopital`, the command takes the derivatives and checks at every use that the form is
0/0 or inf/inf and that g' stays away from 0, all from computed limits.

`:substitute` proves ln x / x -> 0 from w/e^w -> 0 at +inf:

```lisp
(deftendsto ln-over-x :term (/ (real-ln x) x) :at :inf :limit 0
  :substitute (w (real-ln x) :inf (/ w (acl2-exp w))) :lhopital 1)
```

`real-ln` and `real-sqrt` are 0 where the logarithm or the root is not real.
`../limits/library-functions.lisp` proves that they are the community books' `acl2-ln` for x > 0
and `acl2-sqrt` for x >= 0. A limit is refused unless the inner limit is positive, +inf or 0+.

If the limit cannot be proved, the command stops, prints the pending fact and leaves no theorem.

`tends-examples.lisp` has 1/x at 0+, 0-, +inf and -inf; 1/x^2 -> +inf at 0; ax + b with a > 0 and
a < 0; (ax + b)/(cx + d) -> a/c for c > 0; sin(a/x) and e^(a/x) at +inf; e^x and the logistic function at the infinities;
x^n -> +inf for every natural n > 0, and x^n/e^x -> 0 for every natural n. `tends-statements.lisp` restates four of them with explicit bounds, such
as "x > N gives abs(1/x) < eps".

`lhopital-examples.lisp` has x/e^x -> 0, x^3/e^x -> 0 with three uses, e^x/x^2 -> +inf,
x/e^(ax) -> 0 for every a > 0, (ax + b)/(cx + d) -> a/c for every c > 0, sin(x)/x^2 -> +inf at 0+
and -inf at 0-, and (e^(ax) - 1)/x -> a at 0. `lhopital-statements.lisp` restates two of them.

`logarithm-examples.lisp` has ln x at 0+, at +inf and at every a > 0; 1/ln x -> +inf at 1+;
ln x / x -> 0, ln x / sqrt x -> 0 and (ln x)^n / x -> 0 for every natural n, at +inf; x ln x -> 0
at 0+; and sqrt(x + a) - sqrt x -> 0 at +inf for every a > 0. `logarithm-statements.lisp`
restates two of them with explicit bounds and `acl2-ln`.

## Limitations

- An undetermined form is never guessed. x^2 - x at +inf is refused as written, and proved with
  `:same-as (* x (- x 1))`.
- With `:lhopital`, f and g may not divide by the variable. The command decides that g' is not 0
  near the place from the limit of g'. So g' with limit 0 and no known side is refused, even if
  the rule holds; the theorems can still be used by hand.
- `tends-lhopital-zero` asks that g is not 0 near the place, which the classical theorem deduces.
- When f'/g' has no limit the rule says nothing: (x + sin x)/x at +inf is refused with
  `:lhopital`, although it tends to 1.
- Formulas are made of rational numbers, variables, `+ - * /`, constant natural powers,
  `acl2-sine`, `acl2-cosine`, `acl2-exp`, `real-ln` and `real-sqrt`. There are no real exponents,
  no inverse trigonometric functions and no unknown functions. Lean's Mathlib states its rules
  for any function and any filter.
- `:lhopital` does not differentiate `real-ln` or `real-sqrt`: use `:substitute`.
- `:substitute` is given by hand, and its inner limit cannot be a plain real number.

## Certification

Certify `../lhopital`, `../lhopital-tool` and `../limits`, then run

```
ACL2R=/path/to/saved_acl2r ./certify-all.sh
```

`rejections.lsp` has 35 calls that must be refused. `attempts.log` lists every certification
attempt, and `loads.log` the loads without certification.
