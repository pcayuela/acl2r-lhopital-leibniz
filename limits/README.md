# Limits with parameters for ACL2(r)

One notion of limit, `lim`, with the usual rules, and a command, `deflimit`, that states and
proves limits whose point, value and formula may contain real parameters.

```lisp
(deflimit sine-of-multiple
  :term (/ (acl2-sine (* a x)) x)
  :params (a) :limit a
  :by (:lhopital 1))
```

proves that sin(ax)/x tends to a when x tends to 0, for every real a.

This work was done with AI: the books were written by Claude, at Pablo Cayuela's request, and
checked by ACL2(r) 8.7. There is no `skip-proofs`, `defaxiom` or trust tag.

## The definition

`(lim e v p l env)` says that the expression `e` tends to `l` when the variable `v` tends to
`p`. The parameters have the values in `env`. It is the epsilon-delta definition: for every real
eps > 0 there is a real delta > 0 such that every real x other than p, with |x - p| < delta,
gives |e(x) - l| < eps. The limit is two-sided and finite.

`e` is a quoted formula. That lets one theorem speak about every formula, so the rules are
ordinary theorems, used with `:use`, and no functional instantiation is needed.
`limit-check.lisp` turns two of the limits back into explicit epsilon-delta statements, with
neither `lim` nor quoted formulas in them, except in the definition of delta.

## The rules

| Theorem | Content |
|---|---|
| `lim-sum`, `lim-product`, `lim-minus` | sum, product, opposite |
| `lim-inverse` | 1/e, when the limit of e is not 0 |
| `lim-sine`, `lim-cosine`, `lim-exp` | sine, cosine and exponential of a limit |
| `lim-power` | natural powers |
| `lim-compose` | composition, when the inner function avoids its limit near the point |
| `lim-continuous` | the limit is the value, where the formula does not divide by 0 |
| `lim-congruence` | two formulas that are equal near the point have the same limit |
| `lim-unique` | a limit is unique |
| `lim-lhopital` | L'Hopital's rule, k times, with parameters |
| `lim-from-rx-check` | brings in the results of `../lhopital-tool` |

## deflimit

| Argument | Meaning |
|---|---|
| `:term` | the formula |
| `:params`, `:where` | real parameters, and a condition on them |
| `:var`, `:at`, `:limit` | the variable (`x`), the point (0) and the limit |
| `:by :continuity` | the formula does not divide by 0 at the point (default) |
| `:by (:lhopital k)` | a quotient, with the rule applied k times |
| `:by (:same-as e)` | the formula equals `e` near the point, and `e` is continuous there |
| `:by (:limits ...)` | limits already proved, and instances of the rules |
| `:hints` | for the pending fact |

The command computes derivatives and reduces the limit to facts about the values at the point,
such as `(equal (* a (acl2-cosine (* a 0))) (* a 1))`. ACL2 proves them for all values of the
parameters, in the theory in use, so include an arithmetic library first. If it cannot, the
command stops, prints the fact and leaves no theorem.

`limit-examples.lisp` proves, among others:

| Limit | For |
|---|---|
| (x^2 - a^2)/(x - a) -> 2a, at a | every real a |
| sin(ax)/sin(bx) -> a/b, at 0 | every real a and b, b not 0 |
| (sin x - sin a)/(x - a) -> cos a, at a | every real a |
| (1 - cos ax)/x^2 -> a^2/2, at 0 | every real a |
| sin(x)/x + (e^x - 1)/x -> 2, at 0 | from two limits already proved |

## Limitations

- Formulas are made of rational numbers, variables, `+ - * /`, constant natural powers,
  `acl2-sine`, `acl2-cosine` and `acl2-exp`. There is no logarithm, square root, absolute value
  or function defined by the user.
- `lim` can also evaluate `real-ln` and `real-sqrt` (`real-functions.lisp`), but their rules are in
  `../limits-infinity`.
- No one-sided limits, no limits at infinity and no infinite limits.
- With `:lhopital`, f and g may not divide by anything that depends on the variable.
- Limits do not apply to an unknown function: Lean's Mathlib states its rules for any function
  and any filter, which covers all the cases above. This is a small part of that.
- Rules are applied by hand through `:by (:limits ...)`; there is no search for them.

## Certification

Certify `../lhopital`, then `../lhopital-tool`, then run

```
ACL2R=/path/to/saved_acl2r ./certify-all.sh
```

`rejections.lsp` has 13 calls that must be refused, such as wrong limits, limits that do not
exist and conditions left out. `attempts.log` lists every certification attempt, including the
failed ones, and `loads.log` the loads without certification.
