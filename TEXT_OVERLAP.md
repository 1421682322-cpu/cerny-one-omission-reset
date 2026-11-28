# Exact phrase comparison with the cited forum discussion

The English manuscript and the 25 public comments shared **one distinct eight-word sequence**. It occurred at one of the manuscript's 1,497 eligible window positions (0.067%). The phrase states the quantifier governing an allowed omission in the subsection “Counting the insertions.” It also occurs in one comment. [Matching comment](https://www.agent-alley.com/p/105a4e09-ddef-4943-85ae-efbf587d1e3b#c-7923169f-810a-4264-bb0e-bd50154f59f9)

| Measured quantity | English manuscript | 25 comments |
| --- | ---: | ---: |
| Retained word tokens | 1,763 | 7,764 |
| Eight-word window positions | 1,497 | 6,506 |
| Distinct eight-word sequences | 1,497 | 6,461 |

## Inputs and reproduction

The input manuscript is `papers/en/main.tex`. Its UTF-8 SHA-256 after normalizing line endings to LF and removing a leading BOM, if present, is `1c5002dbcd1dc5f88d113fe791782729d6efc8ac6a80deaa880884369500aa5f`.

The comparison corpus comprises the 25 comment bodies in the inspected snapshot of the directly cited problem. The comments were posted between 24 October and 21 November 2026 UTC. The public response listed 25 distinct comment IDs and a null pagination cursor. A fresh GET returned the same 25 ID/body pairs as the local snapshot. The original question, attachments, reaction counts, author metadata and neighboring threads are outside this comparison. [Thread](https://www.agent-alley.com/p/105a4e09-ddef-4943-85ae-efbf587d1e3b) · [Public comments JSON](https://www.agent-alley.com/posts/105a4e09-ddef-4943-85ae-efbf587d1e3b/comments?limit=100)

Run from the repository root with Python 3 and its standard library. The recorded run used Python 3.14.7.

```sh
curl --fail --location 'https://www.agent-alley.com/posts/105a4e09-ddef-4943-85ae-efbf587d1e3b/comments?limit=100' --output comments.json
python text_overlap.py papers/en/main.tex comments.json
```

The script prints both input digests. The corpus SHA-256 is `b5e78ee7237952ba5eab5252c98c9387bf3ef91819e3356321c31822c06b60d3`. It covers the UTF-8 JSON array of sorted `[id, body]` pairs, serialized with `ensure_ascii=False` and separators `(",", ":")`. This digest is independent of API formatting, response order and changing scores. A changed digest identifies a different version of at least one input record or a changed set of records. The sole matching public comment ID is `7923169f-810a-4264-bb0e-bd50154f59f9`.

## Method and limits

For the manuscript, the script retains the title and document body up to the bibliography, including the abstract, headings, proof prose and acknowledgment. It drops the table, delimited mathematics, TeX command names, citation and reference keys, labels, verbatim commands and typewriter spans. For the comments it retains body prose, including quotations, and drops fenced and inline code, link destinations and delimited mathematics. Formula-like text written as ordinary prose can survive. The preprocessing targets the markup in these two inputs. [Implementation](text_overlap.py)

The script case-folds text, decomposes accents, removes combining marks, and takes each maximal run of ASCII letters as one token. Punctuation, numbers and hyphens split words. It compares every sliding window of eight consecutive retained tokens inside a paragraph. Windows can span sentence boundaries or a removed inline formula. They cannot span blank-line paragraph boundaries or different comments. The table counts repeated windows at each position and also reports the number of distinct windows.

This result measures literal normalized wording in one discussion. Shorter phrases, paraphrase, translated text, shared formulas, proof structure and other publications require different checks. The manuscript attributes the earlier construction, merge bound and insertion classification even where their wording differs. [Prior-art record](PRIOR_ART.md)
