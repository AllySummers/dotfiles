---
name: triage-review-findings
description: Verify findings from one or more existing code reviews against the relevant code, consolidate duplicates, and recommend which findings are worth addressing. Use for pasted or linked review reports, PR feedback, or follow-up checks after fixes.
---

# Triage review findings

Give the user one read-only assessment of the supplied findings. Read the pasted or linked reviews. Use the snapshot and merge or deployment scope the user requests. Otherwise, use the target clearly identified by the reviews, such as the current head of a shared PR. If no target is identified, default to the current working tree, including local edits and non-ignored untracked files.

If conflicting targets could change a finding’s validity or priority, clarify which one to assess. State the scope and any assumptions or missing evidence in the report. Verify each finding against that scope even if it refers to an earlier revision or a resolved thread.

## Verify and prioritize

- Account for every distinct finding, including simplifications, optional refactors, tests, docs, and comments. Merge reports of the same underlying issue into one finding with links or references to all relevant sources. Keep findings distinct when their triggers, effects, or fixes differ materially.
- Trace each claim through the actual entry point, callers, and relevant tests or documented contracts. When reproduction would settle the question, run a focused test or isolated check that preserves the user’s files, Git index, and shared data. If that requires changes to the user’s workspace or shared systems, describe the steps and what remains unverified. Confirm whether the issue is present, already addressed, inapplicable, or unverified. For unverified claims, give the missing evidence that would settle them. For a simplification, verify the maintenance cost and any behavior the change must preserve.
- Check whether the behavior the reviewer expects is actually required, even when several reviewers agree. Use the intended product behavior, established decisions, existing workflows, and explicit technical constraints. Identify assumptions that materially affect the finding’s validity or the recommendation. When reviewers disagree, explain which assumptions or evidence account for the disagreement. If a requirement is unclear, explain how the assessment depends on it.
- Assess the concern and the proposed remedy separately. Recommend **fix now**, **follow-up**, **optional**, or **skip**, with a condition when a decision depends on an unresolved requirement or usage question. Explain who is affected, what triggers the issue, and what happens if it is left alone. For narrow cases, distinguish supported behavior from hypothetical scenarios, and weigh likelihood, severity, and recoverability against implementation and maintenance cost. State uncertainty about real usage where it affects priority.
- Recommend the solution that best meets the intended product behavior and explicit constraints. Consider how well it addresses the underlying cause across affected callers, the risk of regressions, and the cost to implement and maintain it. Prefer the smallest change when the trade-offs are comparable. If even the smallest fix costs more than the issue warrants, explain why leaving it alone is reasonable.

## Report

Lead with a short recommendation that refers to finding numbers when useful. Group findings under category headings such as **Bugs**, **Simplifications**, **Tests**, and **Documentation**. Omit empty categories. Use one numbered subheading per finding, such as `### 3. Refresh after an interrupted request drops the draft`. Number across categories, keep those numbers on follow-up, and give new findings new numbers.

Under each numbered finding, use the following sections in order. Omit **Proposed change** when no change is warranted.

**Problem.** Explain what was reported and what the evidence shows, including the current status and the relevant code location.

**Proposed change.** For each recommended code fix, including follow-ups, show the key edit in a short fenced diff or code snippet. Use the actual names and surrounding logic from the reviewed snapshot. A few changed lines with enough context to locate the edit usually suffice. Keep the examples even in long reports and trim repetitive prose. If the exact implementation is uncertain, label the sketch as pseudocode.

- For a change across several components, a short before-and-after call sequence can show how responsibility moves between them.
- For simplifications, show a small before-and-after example when it makes the improvement clearer. A straightforward deletion or rename can fit in one sentence.
- For tests, give the case names and any change in expected behavior. Show test code only when it clarifies the setup or assertion.

Use prose for details the example leaves out. When recommending a broader change, briefly explain why the extra work is worthwhile compared with the smallest viable fix.

**Assessment.** Give the recommendation and why, including the impact and rough complexity when they inform the decision. Link to the code and original findings where available.

Keep already addressed, inapplicable, and unverified findings visible in their categories with a short explanation.
