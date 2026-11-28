"""Compare English TeX prose with an Agent Alley comments JSON, using exact 8-grams."""

import argparse
import hashlib
import json
import re
import unicodedata
from collections import Counter
from pathlib import Path


def without_math(text):
    patterns = (
        r"\\begin\{(align\*?|equation\*?|tabular)\}.*?\\end\{\1\}",
        r"\\\[.*?\\\]", r"\\\(.*?\\\)", r"\$\$.*?\$\$", r"(?<!\\)\$.*?(?<!\\)\$",
    )
    for pattern in patterns:
        text = re.sub(pattern, " ", text, flags=re.S)
    return text


def manuscript_prose(text):
    before, body = text.split(r"\begin{document}", 1)
    title = before.split(r"\title{", 1)[1].split(r"\author{", 1)[0].strip()
    body, _ = body.split(r"\begin{thebibliography}", 1)
    body = title + "\n\n" + body
    body = re.sub(r"(?<!\\)%[^\n]*", "", body)
    body = without_math(body)
    body = re.sub(r"\\verb(.).*?\1", " ", body)
    body = re.sub(r"\\(?:cite|label|ref|eqref|texttt)\{[^{}]*\}", " ", body)
    body = re.sub(r"\\(?:begin|end)\{[^{}]*\}", " ", body)
    body = re.sub(r"\\(?:section|subsection|paragraph)\*?\{([^{}]*)\}",
                  r"\n\n\1\n\n", body)
    body = re.sub(r"\\(?:v|'|\x60|\^|\"|~)\{([A-Za-z])\}", r"\1", body)
    body = re.sub(r"\\['\x60^\"~]([A-Za-z])", r"\1", body)
    return re.sub(r"\\[a-zA-Z]+\*?", " ", body)


def comment_prose(text):
    text = re.sub(r"(?ms)^[ \t]*\x60{3}[^\n]*\n.*?^[ \t]*\x60{3}[ \t]*$", "\n\n", text)
    text = re.sub(r"\x60[^\x60\n]*\x60", " ", text)
    text = re.sub(r"\[([^\]\n]+)\]\(https?://[^)\s]*\)", r"\1", text)
    text = re.sub(r"https?://[^\s)>]+", " ", text)
    return without_math(text)


def analyze(prose):
    text = unicodedata.normalize("NFKD", prose).casefold()
    text = "".join(c for c in text if not unicodedata.combining(c))
    grams = Counter()
    words = 0
    for para in re.split(r"\n\s*\n", text):
        tokens = re.findall(r"[a-z]+", para)
        words += len(tokens)
        grams.update(tuple(tokens[i:i+8]) for i in range(len(tokens)-7))
    return words, grams


def digest(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manuscript", type=Path)
    parser.add_argument("comments", type=Path)
    args = parser.parse_args()
    manuscript = args.manuscript.read_text(encoding="utf-8-sig")
    corpus = json.loads(args.comments.read_text(encoding="utf-8-sig"))
    records = sorted((row["id"], row["body"]) for row in corpus["comments"])
    if len({key for key, _ in records}) != len(records) or not records:
        raise ValueError("Expected nonempty corpus with unique comment IDs")
    paper_words, paper_grams = analyze(manuscript_prose(manuscript))
    corpus_words = 0
    corpus_grams = Counter()
    matched_comments = []
    for comment_id, body in records:
        words, grams = analyze(comment_prose(body))
        common = grams.keys() & paper_grams.keys()
        if common:
            matched_comments.append({"id": comment_id, "distinct_matches": len(common)})
        corpus_words += words
        corpus_grams.update(grams)
    shared = paper_grams.keys() & corpus_grams.keys()
    canonical = json.dumps(records, ensure_ascii=False, separators=(",", ":"))
    print(json.dumps({
        "manuscript_sha256_utf8_lf": digest(manuscript),
        "comment_id_body_sha256": digest(canonical),
        "comments": len(records), "next_cursor": corpus.get("next_cursor"),
        "paper_words": paper_words, "comment_words": corpus_words,
        "paper_8gram_positions": sum(paper_grams.values()),
        "comment_8gram_positions": sum(corpus_grams.values()),
        "paper_distinct_8grams": len(paper_grams),
        "comment_distinct_8grams": len(corpus_grams),
        "shared_distinct_8grams": len(shared),
        "matched_paper_positions": sum(paper_grams[g] for g in shared),
        "matched_comments": matched_comments,
    }, indent=2))


if __name__ == "__main__":
    main()
