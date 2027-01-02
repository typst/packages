#import "@preview/easy-cheatsheet:0.1.0": card, cheatsheet

#show: cheatsheet.with(
  title: "Calculus and Linear Algebra",
  columns: 3,
  size: 9pt,
)

= Calculus

#card[Derivative][
  *Definition* $f$ is differentiable at $x$ if the following limit exists:
  $ f'(x) = lim_(h -> 0) (f(x + h) - f(x)) / h $

  *Rules* for differentiable $f$ and $g$:
  $ (f g)' &= f' g + f g' \
    (f / g)' &= (f' g - f g') / g^2 quad (g != 0) \
    (f compose g)' &= (f' compose g) dot g' $
]

#card[Common derivatives][
  #grid(
    columns: (1fr, 1fr), row-gutter: 0.8em,
    [$(x^n)' = n x^(n - 1)$], [$(e^x)' = e^x$],
    [$(sin x)' = cos x$], [$(cos x)' = -sin x$],
    [$(ln x)' = 1 \/ x$], [$(tan x)' = 1 \/ cos^2 x$],
    [$(arcsin x)' = 1 \/ sqrt(1 - x^2)$], [$(arctan x)' = 1 \/ (1 + x^2)$],
  )
]

#card[Mean value theorem][
  *Thm.* Let $f$ be continuous on $[a, b]$ and differentiable on $(a, b)$. Then there is a $c in (a, b)$ with
  $ f'(c) = (f(b) - f(a)) / (b - a) $
]

#card[Taylor expansion][
  *Thm.* Let $f$ be $n + 1$ times differentiable around $a$. Then
  $ f(x) = sum_(k = 0)^n (f^((k))(a)) / k! (x - a)^k + R_n (x) $
  with the Lagrange remainder, for some $xi$ between $a$ and $x$:
  $ R_n (x) = (f^((n + 1))(xi)) / (n + 1)! (x - a)^(n + 1) $

  *Common series* around $0$:
  $ e^x &= sum_(k = 0)^oo x^k / k! \
    sin x &= sum_(k = 0)^oo (-1)^k x^(2 k + 1) / (2 k + 1)! \
    1 / (1 - x) &= sum_(k = 0)^oo x^k quad (abs(x) < 1) $
]

#card[Integration][
  *Fundamental theorem* If $F' = f$ and $f$ is continuous on $[a, b]$, then
  $ integral_a^b f(x) dif x = F(b) - F(a) $

  *By parts*
  $ integral_a^b f' g dif x = [f g]_a^b - integral_a^b f g' dif x $

  *Substitution*
  $ integral_a^b f(g(x)) g'(x) dif x = integral_(g(a))^(g(b)) f(u) dif u $
]

= Linear algebra

#card[Determinant and inverse][$A, B in RR^(n times n)$

  $ det(A B) = det A dot det B, quad det A^T = det A $
  $A$ is invertible if and only if $det A != 0$. For $n = 2$:
  $ mat(a, b; c, d)^(-1) = 1 / (a d - b c) mat(d, -b; -c, a) $
]

#card[Eigenvalues][
  *Definition* $lambda$ is an eigenvalue of $A$ with eigenvector $v != 0$ if $A v = lambda v$. The eigenvalues are the roots of
  $ det(A - lambda I) = 0 $

  *Properties* counted with multiplicity:
  $ sum_i lambda_i = tr A, quad product_i lambda_i = det A $

  *Thm. (spectral)* Every symmetric $A in RR^(n times n)$ has an orthonormal basis of eigenvectors, so $A = Q Lambda Q^T$ with $Q^T Q = I$.
]

#card[Definite matrices][$A = A^T in RR^(n times n)$

  *Definition* $A$ is positive definite if $x^T A x > 0$ for all $x != 0$.

  *Thm.* The following are equivalent:
  + $A$ is positive definite;
  + all eigenvalues of $A$ are positive;
  + all leading principal minors of $A$ are positive.
]

#card[Least squares][
  If $A$ has full column rank, then $norm(A x - b)^2$ is minimal at
  $ x_* = (A^T A)^(-1) A^T b $
]

= Probability

#card[Conditional probability][
  *Definition* For $P(B) > 0$, $P(A | B) = P(A inter B) \/ P(B)$.

  *Thm. (Bayes)* If $B_1, ..., B_n$ partition the sample space and all $P(B_i) > 0$, then for $P(A) > 0$
  $ P(B_i | A) = (P(A | B_i) P(B_i)) / (sum_j P(A | B_j) P(B_j)) $
]

#card[Expectation and variance][
  $ EE[a X + b Y] &= a EE[X] + b EE[Y] \
    "Var"(X) &= EE[X^2] - EE[X]^2 \
    "Var"(a X + b) &= a^2 "Var"(X) \
    "Cov"(X, Y) &= EE[X Y] - EE[X] EE[Y] $
  If $X$ and $Y$ are independent, then $"Cov"(X, Y) = 0$ and $"Var"(X + Y) = "Var"(X) + "Var"(Y)$.
]

#card[Common distributions][
  #table(
    columns: (1.1fr, 1.9fr, 0.9fr, 1fr),
    stroke: (x, y) => if y > 0 { (top: 0.4pt) },
    inset: (x: 2pt, y: 4pt),
    align: horizon,
    table.header[*Name*][*Density or mass*][*Mean*][*Variance*],
    [Binomial], [$binom(n, k) p^k (1 - p)^(n - k)$], [$n p$], [$n p (1 - p)$],
    [Poisson], [$lambda^k e^(-lambda) \/ k!$], [$lambda$], [$lambda$],
    [Exponential], [$lambda e^(-lambda x)$], [$1 \/ lambda$], [$1 \/ lambda^2$],
    [Normal], [$e^(-(x - mu)^2 \/ (2 sigma^2)) \/ sqrt(2 pi sigma^2)$], [$mu$], [$sigma^2$],
  )
]
