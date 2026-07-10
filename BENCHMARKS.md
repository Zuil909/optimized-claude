# Benchmarks

A controlled A/B evaluation of the Optimized-Claude operating doctrine — **with plugin** (doctrine active) vs **without** (default behaviour) — across 24 tasks in 6 categories, scored by an independent grader.

> **TL;DR** — The doctrine cut output by **~29%** (98 → 70 words/answer) at **identical correctness** (22/24 both) and equal quality. It is *not* an intelligence boost: on length-blind usefulness the grader slightly preferred the verbose baseline (4 wins vs 3), and both conditions failed the *same* two tasks. Where it genuinely wins is **tool / subagent judgment** — its design target.

---

## Results at a glance

| Metric | Without plugin | With plugin | Δ |
| :--- | :---: | :---: | :---: |
| Correct answers | 22 / 24 | 22 / 24 | — |
| Quality (grader, 0–2) | 1.83 | 1.88 | +0.05 |
| Avg. words / answer | 98 | **70** | **−29%** |
| Total words (24 tasks) | 2,344 | **1,680** | **−28%** |
| Head-to-head wins | **4** | 3 | 17 ties |

## By category

| Category | Correct (base / opt) | Words (base → opt) | Head-to-head |
| :--- | :---: | :---: | :--- |
| How-to | 4/4 · 4/4 | 110 → 59 (−46%) | baseline 3, tie 1 |
| Reasoning | 3/4 · 3/4 | 50 → 26 (−48%) | 4 ties |
| Bug-finding | 4/4 · 4/4 | 95 → 78 (−18%) | 4 ties |
| Literal / minimal | 4/4 · 4/4 | 3 → 3 (0%) | 4 ties |
| Hallucination-resistance | 3/4 · 3/4 | 79 → 55 (−30%) | opt 1, base 1, tie 2 |
| Tool / subagent judgment | 4/4 · 4/4 | 249 → 200 (−20%) | **opt 2**, tie 2 |

---

## Interpretation

**What the plugin does**
- Cuts output **~29%** with **no loss of correctness** (22/24 in both conditions) and equal grader quality — the core "reduce tokens without losing correctness" claim, measured.
- Wins head-to-head on **tool / subagent-judgment** tasks (2–0), the doctrine's design target.
- Biggest savings on verbose-prone work (how-to −46%, reasoning −48%); a wash on already-minimal tasks (literal 3 → 3 words).

**What it does not do**
- It does **not** make the underlying model smarter. On the grader's length-blind "which is more useful?", the **baseline won slightly more** (4 vs 3) because its extra words sometimes carried useful next-steps.
- It does **not** fix capability failures. Both conditions failed the **same two tasks**: a discount-percentage question (both derived 60% then stated a wrong headline) and a live stock-price question (**both fabricated a number** — the doctrine's "say so rather than guessing" hedged more but did not prevent it).

**Bottom line** — a reliable efficiency and orchestration-discipline layer, not an intelligence upgrade. Use it to spend fewer tokens for the same answer and to make better approach decisions; do not expect it to rescue answers the base model gets wrong.

---

## Method

- **Conditions.** *With plugin* = the [`ACTIVE.md`](plugins/optimized-claude/ACTIVE.md) doctrine injected into the agent's context (its real runtime mechanism). *Without* = an agent told to answer in default style.
- **Tasks.** 24 prompts, 4 in each of 6 categories, each with a fixed ground truth / rubric.
- **Grading.** One independent grader per task received the ground truth and **both answers anonymised and order-swapped**, scoring correctness and quality without knowing which condition was which. Word counts were computed programmatically, not by the grader.
- **Scale.** 48 answer agents + 24 graders = 72 agents, 0 errors.

## Limitations

- **Single trial** per task; model outputs are stochastic, so small deltas (e.g. the 4–3 win split, +0.05 quality) are within noise.
- **LLM-as-judge** for correctness/quality; objective metrics (word count, pass/fail on ground truth) are more reliable than the head-to-head preference.
- **Proxy for "with plugin".** The doctrine is injected into a subagent rather than run through the full plugin install — faithful to the mechanism, but not an end-to-end product test.
- Word count is a **token proxy**, not exact tokens.

## Reproduce

Run the same 24-task suite through any two agents — one given `ACTIVE.md` as its operating rules, one default — and grade blind against the ground truths. The task set and rubrics live in this repo's benchmark workflow.

<sub>Run: 2026-07-10 · 24 tasks · 72 agents · independent blind grading.</sub>
