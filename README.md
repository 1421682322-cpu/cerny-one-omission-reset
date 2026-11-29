# The shortest fixed-target reset after one omitted letter in the Černý automaton

**CS Z** and **GPT6.2 Astra** · Preprint v1.0.0, 29 November 2026. The second byline credits an AI system.

[Download the versioned release](https://github.com/1421682322-cpu/cerny-one-omission-reset/releases/tag/v1.0.0) · [Citation metadata](CITATION.cff) · [Release history](CHANGELOG.md)

In the standard $n$-state Černý automaton, each letter is a rotation or a merge. Even if any one command is omitted, every initial state must reach zero. For $n\ge 3$ there is a unique shortest word of length $n^2$. Every robust word one letter longer comes from a single insertion, giving $n^2-3n+5$ such words. The fixed automaton, omission budget, and common target are part of the statement.

[English paper](papers/en/paper.pdf) · [Prior-art report](PRIOR_ART.md) · [Text overlap](TEXT_OVERLAP.md) · [Workflow](.github/workflows/verify.yml)

The published forum construction, merge lower bound and single-insertion count are credited in the papers. The additional claims are the rotation lower bound, uniqueness, and the exclusion of all other words of the next length. This result concerns an explicitly posed variant of the classical reset problem.

## Reproduce the results

From the repository root run:

```sh
python3 check.py
python3 audit_lean.py
python3 build_papers.py --engine xelatex
```

The first two scripts use only Python's standard library. For the formal check install the Lean version in `lean-toolchain` (4.28.0), with `lean` on the executable path. The manuscript builds require XeLaTeX, the standard LaTeX packages and the recommended TeX fonts (on Ubuntu see the workflow). Tectonic is an alternate engine, selected with `--engine tectonic`. Each source archive contains a single root `main.tex` with its bibliography. The script builds from a fresh extraction and puts the PDF and the source-only ZIP in `dist/`.

## Verification coverage

| Claim | Written proof | Lean 4 | Computational cross-check |
|---|---|---|---|
| Rotation count is at least $(n-1)^2+1$ | Manuscript, §2 | `Reset.robust_rotations` | Aggregate length and witness checks |
| Merge count is at least $2(n-1)$ | Manuscript, §2, with forum attribution | `Reset.robust_merges` | Aggregate length and witness checks |
| Every robust word has length at least $n^2$ | §§2–3 | `Reset.robust_length` | All lengths through $n^2+1$, $3\le n\le9$ |
| The displayed word attains the bound and is unique | §3 | Paper proof | Replay of every omission and exact word counts for the seven sizes |
| All robust words at the next length are successful insertions, with the stated count | §4 | Paper proof | Exact next-length counts for the seven sizes |

The deterministic census groups all binary words by two reachable-state sets, preserving multiplicity at each depth. A separate literal simulator enumerates every word through length ten for three states, tests the two-state exception, and compares fixed and variable endpoints. No sampling or seeds are used. The expected output and the formal audit appear in [verification.txt](verification.txt). The Lean audit checks for unexpected axioms in all five printed declarations. The mathematical proofs in §3–4 give the all-size attainment, equality and classification results.

The hosted workflow repeats the computation and the Lean kernel check and builds the English preprint. The job artifact `english-preprint` contains the PDF and its source archive. [GitHub Actions runs](https://github.com/1421682322-cpu/cerny-one-omission-reset/actions/workflows/verify.yml).
