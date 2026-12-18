---
title: "Fubini's Theorem Is Equivalent to Countable Additivity"
---

Can we sample a natural number uniformly at random? If we accept the usual
axioms of probability, the answer is no: suppose for every singleton we have
$\mu(\{n\}) = \varepsilon$. Then, according to the countable additivity
axiom, we have
$$
\mu(\mathbb{N}) = \sum_{n=0}^\infty \mu(\{n\}) = \sum_{n=0}^\infty \varepsilon
$$
which would equal zero if $\varepsilon=0$ and would diverge if $\varepsilon>0$,
contradicting the axiom that states $\mu(\mathbb{N})=1$.

This is another proof: suppose $X$ and $Y$ are i.i.d. samples from
$\mu$. Then what is the probability that $X < Y$? If we fix $X$, we can argue
that almost surely $Y$ must be greater than $X$, so the probability is $1$.
On the other hand, if we fix $Y$, we can argue that there are only finitely many
numbers less than $Y$, so the probability that $X < Y$ must be zero. To put it
more formally, we have
$$
\iint \mathbf{1}_{\{x<y\}} \  d\mu(x) d\mu(y) = \int 0 \  d\mu(y) = 0
$$
while
$$
\iint \mathbf{1}_{\{x<y\}} \  d\mu(y) d\mu(x) = \int 1 \  d\mu(x) = 1.
$$
This contradicts the conclusion of Fubini's theorem that states we can exchange
the order of the integrals.[^1]

[^1]: Bruno de Finetti discusses this argument in *Probability, Induction and
    Statistics: The Art of Guessing* (Wiley, 1972), 99. De Finetti notes that in
    1935 Cantelli attributed the argument to Paul Lévy. Nicholas DiBella,
    “The Qualitative Paradox of Non-Conglomerability,” *Synthese* 195, no. 3
    (2018): 1181–1210, n. 10, traces the argument to an earlier example
    published by de Finetti in 1930.

In fact, every failure of countable additivity lets one to reconstruct a
version of the paradox above. In this way, one can prove that the conclusion of
Fubini's theorem is equivalent to countable additivity.

Let $\mu$ be a finitely additive probability measure on the measurable space
$(\Omega, \mathcal F)$. We say that $\mu$ has the *Fubini property* if for every
bounded $\mathcal F \otimes \mathcal F$-measurable function
$f \colon \Omega \times \Omega \to \mathbb R$, the functions
$$
g(x) = \int f(x,y) d\mu(y), \qquad h(y) = \int f(x,y)d\mu(x)
$$
are $\mathcal F$-measurable and satisfy
$$
\int g d\mu = \int h d\mu.
$$

**Theorem.** Let $\mu$ be a finitely additive probability measure on a
measurable space $(\Omega, \mathcal F)$. The measure $\mu$ has the
Fubini property if and only if it is countably additive.

*Proof.* One implication is well known.

For the other implication, assume that $\mu$ is not countably additive; *i.e.*,
there are disjoint sets $A_1, A_2, \cdots$ such that
$\sum_{n=1}^\infty \mu(A_n) < \mu \left( \bigcup_{n=1}^\infty A_n \right)$. Let
$B_n = \bigcup_{k=n}^\infty A_k$. Then we have $B_n \downarrow \varnothing$.
By finite additivity, for each $n$ we have
$$
\mu(B_n) = \mu(B_1) - \sum_{k=1}^{n-1} \mu(A_k)
$$
so
$$
b = \lim_{n \to \infty} \mu(B_n) = \mu(B_1) - \sum_{k=1}^\infty \mu(A_k) > 0.
$$
By discarding finitely many initial terms, assume $\mu(B_1) < 2b$. On
$B_1$ define the function $r(x) = \max \{n : x \in B_n\}$ and extend it by zero
elsewhere. Now for every $x \in B_1$ we have
$$
\int \mathbf 1_{\{0 < r(x) < r(y)\}} \, d\mu(y)
= \mu(B_{r(x)+1}) \geq b
$$
while for every $y \in B_1$ we have
$$
\int \mathbf 1_{\{0 < r(x) < r(y)\}} \, d\mu(x)
= \mu(B_1) - \mu(B_{r(y)})
\leq \mu(B_1) - b < b.
$$
Consequently,
$$
\iint \mathbf{1}_{\{0 < r(x) < r(y)\}} \ d\mu(x) d\mu(y) < b \mu(B_1)
\leq
\iint \mathbf{1}_{\{0 < r(x) < r(y)\}} \ d\mu(y) d\mu(x)
$$
showing that $\mu$ does not satisfy the Fubini property.
