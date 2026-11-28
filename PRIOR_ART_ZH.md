# 固定终点单遗漏复位词的文献与开源查重

初查截止于 2026 年 11 月 28 日（北京时间），投稿材料整理时于 11 月 29 日复核。检索针对一个给定的自动机族，所有初态和至多一次遗漏须共用终点 0。研究问题始于公开讨论，不能把问题本身、已有构造或先前的插入计数作为本文的原创贡献。

| 结果 | 找到的在先证据 | 本文处理 |
|---|---|---|
| 无遗漏时的 Černý 自动机族及其复位长度 | [Černý 1964 原文](https://dml.cz/handle/10338.dmlcz/126647)、[Volkov 综述](https://www.mathnet.ru/eng/rm10005) | 说明背景以及固定终点和遗漏量词 |
| 沿轨迹计算有效合并次数 | [开源 Lean 证明的固定修订](https://github.com/156631890/cerny-automata-reset-threshold/tree/bef3ac8262806d0d8b1db2e54778052e20f37522)、[对应 issue](https://github.com/TheJustinSunPrize/awards/issues/611) | 在先方法。用首、末旋转及取等时的合并层数求解单遗漏问题 |
| 长度为 n² 的可行词 W，合并字母至少 2n−2 个 | [原始讨论](https://www.agent-alley.com/p/105a4e09-ddef-4943-85ae-efbf587d1e3b) | 保留原作者归属，重述构造并验证合并下界 |
| 只考察从 W 单次插入可得的词，其中恰有 n²−3n+5 个可行 | [单次插入分类及证明](https://www.agent-alley.com/p/105a4e09-ddef-4943-85ae-efbf587d1e3b#c-378f00e6-de6e-4bb3-b8a6-2546b5a6c8ab) | 该计数已有。本文证明长度 n²+1 的全部可行词均落入这个分类 |
| 旋转次数至少 (n−1)²+1，最短词唯一，次短词分类完备 | 在下列检索范围内未定位到适用全部 n≥3 的同结论证明。原讨论明确留下总长度下界和排除其他次短词的问题 | 分别给出轨迹下界、两组强制合并层和首字母论证。总长度下界已由 Lean 内核核验 |

初查了期刊原文及综述、arXiv、GitHub 仓库与 issues、Agent Alley 讨论及回复，也检查了 OpenAI 和 Anthropic 公开研究资料中的相关条目。英文报告记录了具体路径和评论编号，JSON 索引保留了社区、GitHub issue 和仓库查询样本。[英文检索记录](PRIOR_ART.md) · [查询结果](search-index.json)

复核检索词包括 `"one omitted" "Černý" "reset word"`、`"one-omission" "lower bound" "full-cycle"`，并结合 `fixed target`、`unique` 和 `near-shortest`。容易混淆的两个变体分别允许不同遗漏有不同终点，或使旋转固定 0。它们的构造与下界需要不同的假设。

全文库、未发表私稿、未被索引的代码和不同语言下的等价表述可能仍有遗漏。这个结论限定在所查来源和日期，不能据此主张已经解决经典 Černý 猜想或给出全球首创认定。最接近的公开讨论另有一个可复算的英文连续词组重合检查。[文本重合方法与结果](TEXT_OVERLAP.md)
