---
name: pr-description-v2
description: Draft or revise PR titles and descriptions for human reviewers. Explain the problem, the decisions behind the change, and what the available evidence shows.
disable-model-invocation: true
---

# Write a PR for the person reviewing it

Use when the user invokes `pr-description-v2`. Write for a teammate who knows the product but missed the standup. They should be able to skim what changes, then find the reason and the evidence they need to review it.

## Establish the facts

Read the repo instructions and applicable PR template, the current title and body, and the full diff. Look for the motivation in the supplied context, linked issue, design, or relevant discussion. The diff establishes what the patch does. A plausible explanation for why the team chose it still needs support. If the motivation is unclear, describe the concrete problem you can establish and ask the author only if the missing reason materially changes the description. Flag conflicts between the implementation and the stated intent.

For an open PR, use its current remote head. For a proposed PR, use the requested local changes. In a stack, compare with the immediate parent (trunk for the first layer). If the base brings in unrelated work, flag it. Mention a dependency only when it changes a review or rollout decision. For noisy moves or reverts, compare the old and new code before claiming what changed.

## Structure the PR body

Use a short, specific PR title. Always start the body with `## Overview`. Summarize what changes for the user, caller, or maintainer. A sentence is enough for a single outcome. Use a short paragraph, a few bullets, or a sentence followed by bullets when distinct outcomes are easier to scan. Each bullet should add something the opening hasn't already said.

Put `### Why?` directly after the overview text. Explain who encounters the problem, what happens today, and why it matters. For preparatory work, name the constraint or the next change it enables. Even a small fix gets a rationale. Give the reader the context they would have missed in standup.

Follow with `### Approach` when someone could follow the diff and still wonder why this implementation was chosen. Name the decision and the constraint or tradeoff that shaped it. Mention an alternative if knowing why it fell short helps the reviewer assess the choice. If a discussion settled the question or documented behavior shaped the design, summarize the relevant point and link directly to the comment, decision record, or docs section. The explanation should make sense without opening the link. One or two sentences usually suffice. If the reason fits naturally under `Why?` or an existing template heading, keep it there.

For a visible change, place `### Screenshots` after the rationale and any approach. Follow with `### Testing` when there is useful coverage or validation to explain. Put actionable `### Rollout` notes or a specific `### Feedback wanted` question at the end when relevant.

Keep `## Overview` first even when the repo template begins elsewhere. Use it for a template's summary prompt if the heading name is flexible. After it, fill the sections the template or existing description asks for, preserving required headings, their relative order, checklists, and automation markers. A required `## Motivation` or `## Validation` can serve the same purpose as `### Why?` or `### Testing`. Add sections where they supply missing context. Preserve the author's wording, links, and media. Flag missing required facts with a visible TODO and omit inapplicable optional sections where permitted.

Keep file tours and chronological lists of edits out of the overview. If reviewers have a decision to make, `Feedback wanted` can give them the specific question, such as “Should Back restore the filter after the saved view has been deleted?” A brief question can also sit beside the choice it concerns.

## Choose the detail that helps review this change

- **Product or UI.** Name the user's task and show the visible change with a screenshot. For a comparison, show the same state before and after with short captions, in standalone blocks. A short recording can show motion, focus, or a sequence. Preserve existing media and describe only what it shows. Reserve a visible media TODO for a capture the author requested or the repo requires. When a further capture might help, suggest it in the handoff and let the draft stand on the evidence available.
- **API or tooling.** Explain what the caller can now do or rely on. A single invocation, input/output pair, or sentence about a default may be enough. Include compatibility, failure behavior, or migration steps when they affect an actual consumer.
- **Internal or staged work.** Name the concrete maintenance problem or the work this enables. Explain a surprising dependency or sequencing constraint. A rollout section earns its place when someone has to act.
- **Performance or investigation.** Lead with what the finding means for the affected workload. Give the baseline, result, and relevant conditions next. Link the detailed benchmark or put it in a collapsible `<details>` block when reviewers need to inspect it. Introduce a large table or code sample only after the reader knows the question it answers.

## Interpret the evidence

Add `Testing` when a brief account of the coverage helps someone judge the change. Read the relevant tests, including existing ones. In a sentence or two, describe the main scenarios they exercise and what they check about the changed behavior. Mention the test layer or environment when it affects what the test can establish. For example, reading rows back from Postgres checks the stored data. Link to the specific test when it would help the reviewer inspect the cases.

Use the same `Testing` section for validation, including an observed manual result, benchmark, or unusual CI finding. Give the scenario, what happened, what that establishes, and any limit that matters. A template's required `Validation` section can hold both coverage and observations. If the template requires separate fields for both, put coverage under Testing and observed results under Validation. Leave routine lint, build, typecheck, test counts, and green CI results in CI. Include manual steps only when requested or when the reviewer needs a particular setup to assess the change themselves.

Describe an assertion in the present tense (“the test checks…”). Claim a run outcome only when there is evidence of that run. Attribute supplied results you did not observe. Mention a gap when it affects the decision, such as an end-to-end test that exercises the checkout UI with a simulated payment response.

## Finish the draft

Read the rationale as if you had missed the discussion. Could you explain why the problem is worth fixing? Does the body tell you what success looks like and why the team made any surprising choice? For examples with and without repo templates, see [sample descriptions](references/examples.md).

Draft in chat or publish as requested. For an authorized remote edit, recheck the base, head, and existing body, preserve concurrent edits, and verify the saved text. Follow the applicable disclosure instructions. Call out any unresolved factual question or visible placeholder in the handoff.
