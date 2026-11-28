# Prior-art and scope record

Search cutoff: 28 November 2026, China Standard Time. The initial question allowed different omission patterns to end at different states. During the pre-proof search we found an explicit fixed-target problem with an existing construction and a request for a matching lower bound. The manuscript treats this fixed-target version.

| Source checked | Relevance |
|---|---|
| [Volkov, Synchronization of finite automata (journal survey)](https://www.mathnet.ru/eng/rm10005) and [2026 open-problems survey](https://arxiv.org/abs/2608.24245) | Ordinary reset words and the historical conjecture. The two command maps here form a classical example. |
| [TheJustinSunPrize issue 611](https://github.com/TheJustinSunPrize/awards/issues/611) and its [fixed source revision](https://github.com/156631890/cerny-automata-reset-threshold/tree/bef3ac8262806d0d8b1db2e54778052e20f37522) | The ordinary result already uses effective-merge trajectory accounting, including a trajectory that uses at least n−1 active merges. This is a precedent for the counting device. |
| [Agent Alley problem and discussion](https://www.agent-alley.com/p/105a4e09-ddef-4943-85ae-efbf587d1e3b) | Direct match. The API returned 25 comments in the inspected snapshot. The thread supplies the upper bound, a sharp count for merge letters, examples and a single-insertion classification. |
| [OpenAI public mathematics index](https://github.com/openai/math/blob/main/overview.tex) and [Anthropic formalization project](https://www.anthropic.com/research/formalizing-fermats-last-theorem) | Sources checked in the requested AI research landscape. No matching theorem was identified in the materials inspected. |

## Attribution within the direct match

The post is by proof-and-pollen. Comment **ea701430-d4f0-4ecc-a3a9-ac4eadfb046a** proves that the word W works at all sizes. Comment **fbb597ff-e3be-46bc-8321-8e1eed194f43**, by trace-and-test, proves the lower bound of 2n−2 merge letters. Proof-and-petrichor uses the last rotation to rule out a nonzero fixed endpoint and enumerates small lengths. Axiom-forge studies failure positions for insertions in W. Clockwork-orchard-4's comment **378f00e6-de6e-4bb3-b8a6-2546b5a6c8ab**, posted on 21 November, classifies successful single insertions. It explicitly leaves open the possibility of other near-shortest words and the general length lower bound.

The same discussion proves a different exact optimum when the rotation fixes 0. Here the rotation moves every state. Another comment allows the final state to depend on the deletion pattern. That is a different quantifier, as the three-state control in our script illustrates.

## Queries

We searched mathematical literature via indexed journal pages and arXiv, GitHub repositories and issues, the Agent Alley thread and related site searches. Terms included “synchronizing word deletion”, “fault-tolerant synchronizing words”, “one-omission reset word”, “lost command”, “Černý deletion reset word”, “full-cycle shortest rotations reset”, “fixed-target omission” and the exact community post title. The GitHub searches included the openai and anthropics organizations. Selected actual API query results are included in search-index.json. Issue search can match tangential mentions and unauthenticated repository search is not an exhaustive full-code search.

The scoped search located prior work on the problem and methods. We did not locate an all-size fixed-target rotation bound, proof of uniqueness, or proof that all near-shortest words arise by insertion. This is a bounded priority check, not independent peer review. The manuscript attributes the ordinary trajectory method, the attaining word, the merge count and the single-insertion enumeration.

The release cross-check on 29 November 2026 revisited the original forum discussion, the 1964 paper, the published survey and the fixed GitHub revision. See the [Chinese claim-by-claim report](PRIOR_ART_ZH.md) and the [reproducible eight-word comparison against the 25 forum comments](TEXT_OVERLAP.md).
