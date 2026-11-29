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

Use a short, specific PR title. Always start the body with `## Overview`. Say what changes for the user, caller, or maintainer, and include the reason here when it fits naturally. If this already gives the reviewer what they need, the overview can stand alone.

Prefer bullets throughout the PR description. Give each distinct outcome, decision, or test scenario its own bullet so a reviewer can scan them. Use a sentence or short paragraph when it reads more clearly, such as for a single change or a decision whose rationale belongs in the same thought.

Add an optional section only when it answers a distinct review question. When applicable, use this order:

- `### Why?` — What context would someone who missed the discussion need? Explain the problem and its impact, or the constraint that makes preparatory work necessary. Include this heading when the motivation needs more room than the overview gives it.
- `### Approach` — Which decision would still need explaining after reading the diff? Give the constraint or tradeoff that shaped it. If a discussion or document informed the choice, summarize the relevant point and link to it. A decision that fits naturally alongside the rationale can go there.
- `### Screenshots` — What is easier to see than describe? Place the media beside the behavior it illustrates, or give it this heading when that makes it easier to find.
- `### Testing` — What do the tests or observations establish about this change? Include the scenarios, results, or limits that help someone judge the behavior. One sentence can be enough.
- `### Rollout` — What does someone have to do to release this change? Include concrete manual steps established by the change or release plan, such as setting a required environment variable before deployment. Omit work the pipeline handles, including CI-managed database migrations.
- `### Feedback wanted` — What specific decision do you need from the reviewer? A short question can also sit beside the choice it concerns.

Keep `## Overview` first even when the repo template begins elsewhere. Use it for the template's summary if the name is flexible. Fill the sections the template requires and any the author explicitly requests. Preserve required headings, their relative order, checklists, and automation markers. A required `## Motivation` or `## Validation` can carry the rationale or testing evidence. Flag missing required facts with a visible TODO.

Keep unresolved review findings and their reproductions in the review thread. Before adding or retaining a finding as testing, validation, or a pre-deploy step, ask whether you would include it without the comment. The intended behavior may warrant a manual check, the author or team may have requested one, or the release plan may require an action. Reproducing a reported issue alone establishes neither a validation requirement nor a release step. A generic manual-testing checkbox in a template supplies no additional reason to include it.

Write each outstanding manual check or release step once as a GitHub task item (`- [ ]`). For a check, name the action and the observable result that would count as success. Use Testing or Validation for behavior checks and Rollout for release steps. If a required template checklist already covers the task, use that entry. Mark it `- [x]` only when completion is confirmed.

When revising an existing description, keep the author's useful wording, links, and media. Merge or remove optional headings when their content fits elsewhere. Give each point one home.

For any link to a file in the PR, use the head repository and branch name in the URL so the link follows new pushes. Update retained commit-pinned file links to that branch when revising the description.

## Choose the detail that helps review this change

- **Product or UI.** Name the user's task and show the visible change with a screenshot. For a comparison, show the same state before and after with short captions, in standalone blocks. A short recording can show motion, focus, or a sequence. Preserve existing media and describe only what it shows. Reserve a visible media TODO for a capture the author requested or the repo requires. When a further capture might help, suggest it in the handoff and let the draft stand on the evidence available.
- **API or tooling.** Explain what the caller can now do or rely on. A single invocation, input/output pair, or sentence about a default may be enough. Include compatibility, failure behavior, or migration steps when they affect an actual consumer.
- **Internal or staged work.** Name the concrete maintenance problem or the work this enables. Explain a surprising dependency or sequencing constraint.
- **Performance or investigation.** Lead with what the finding means for the affected workload. Give the baseline, result, and relevant conditions next. Link the detailed benchmark or put it in a collapsible `<details>` block when reviewers need to inspect it. Introduce a large table or code sample only after the reader knows the question it answers.

## Interpret the evidence

Add `Testing` when a brief account of the coverage helps someone judge the change. Read the relevant tests, including existing ones. Summarize the scenarios they exercise and what they check about the changed behavior. Omit routine links to test files. Mention the test layer or environment when it affects what the test can establish. For example, reading rows back from Postgres checks the stored data.

Use the same `Testing` section for validation, including an observed manual result, benchmark, or unusual CI finding. Give the scenario, what happened, what that establishes, and any limit that matters. When behavior is hard to cover automatically and a manual check is useful, put the outstanding check here with its expected observable result. A template's `Validation` section can hold both coverage and manual checks. If it requires separate fields, put automated coverage under Testing and manual checks and observed results under Validation. Leave routine lint, build, typecheck, test counts, and green CI results in CI.

Describe an assertion in the present tense (“the test checks…”). Claim a run outcome only when there is evidence of that run. Attribute supplied results you did not observe. Mention a gap when it affects the decision, such as an end-to-end test that exercises the checkout UI with a simulated payment response.

## Finish the draft

Read the draft as if you had missed the discussion. Can you tell why the change is worth making? For each optional section, ask “What would the reviewer lose if I removed this?” Cut repeated points. If one useful detail remains and it reads naturally elsewhere, move it there. For examples ranging from a one-sentence overview to a design tradeoff, see [sample descriptions](references/examples.md).

Draft in chat or publish as requested. For an authorized remote edit, recheck the base, head, and existing body, preserve concurrent edits, and verify the saved text. Follow the applicable disclosure instructions. Call out any unresolved factual question or visible placeholder in the handoff.
