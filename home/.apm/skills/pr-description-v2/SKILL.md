---
name: pr-description-v2
description: Draft or revise PR titles and descriptions for human reviewers. Explain the problem, the decisions behind the change, and what the available evidence shows.
disable-model-invocation: true
---

# Write a PR for the person reviewing it

Use when the user invokes `pr-description-v2`. Write for a teammate who knows the product but missed the standup. After the opening, they should know what prompted the change and be able to judge whether it does the right thing.

## Establish the facts

Read the repo instructions and applicable PR template, the current title and body, and the full diff. Look for the motivation in the supplied context, linked issue, design, or relevant discussion. The diff establishes what the patch does. A plausible explanation for why the team chose it still needs support. If the motivation is unclear, describe the concrete problem you can establish and ask the author only if the missing reason materially changes the description. Flag conflicts between the implementation and the stated intent.

For an open PR, use its current remote head. For a proposed PR, use the requested local changes. In a stack, compare with the immediate parent (trunk for the first layer). If the base brings in unrelated work, flag it. Mention a dependency only when it changes a review or rollout decision. For noisy moves or reverts, compare the old and new code before claiming what changed.

## Give the reader a starting point

Use a short, specific title that names the outcome. Open the body with a compact paragraph about the situation a user, caller, or maintainer encounters. Explain what they should experience after this change. Include the decision a reviewer might reasonably question and the constraint or tradeoff behind it. A ticket or design link can carry the history once the relevant fact is in the body.

Use that order consistently and scale the formatting to the material. A small fix can fit in a paragraph. Use bullets for distinct behaviors or choices a reviewer will compare. Give a topic its own heading when readers would look for it separately. Keep a one-sentence rationale beside the behavior it explains. Skip file tours, chronological accounts of the work, repeated summaries, and generic assurances. Keep an identifier or implementation detail when it explains a decision or directs attention to something surprising.

Follow required repo headings, order, checklists, and automation markers. When editing, preserve the author's useful wording, issue links, media, and managed blocks. Restore missing required fields and remove empty optional ones where permitted. Mark missing required information visibly and flag it in the handoff.

## Choose the detail that helps review this change

- **Product or UI.** Name the task and show the affected screen. Include a screenshot for a visible change when it helps the reviewer see the result. For a comparison, show the same state before and after with short captions, in standalone blocks. A short recording can show motion, focus, or a sequence. Give steps or a preview link when the state is hard to reach. Preserve existing media and describe only what it shows. Reserve a visible media TODO for a capture the author requested or the repo requires. When a further capture might help, suggest it in the handoff and let the draft stand on the evidence available.
- **API or tooling.** Explain what the caller can now do or rely on. A single invocation, input/output pair, or sentence about a default may be enough. Include compatibility, failure behavior, or migration steps when they affect an actual consumer.
- **Internal or staged work.** Name the concrete maintenance problem or the work this enables. Explain a surprising dependency or sequencing constraint. A rollout section earns its place when someone has to act.
- **Performance or investigation.** Lead with what the finding means for the affected workload. Give the baseline, result, and relevant conditions next. Link the detailed benchmark or put it in a collapsible `<details>` block when reviewers need to inspect it. Introduce a large table or code sample only after the reader knows the question it answers.

## Interpret the evidence

Leave routine lint, build, typecheck, test counts, and green CI results in CI. Use a verification paragraph or section when it adds information a reviewer needs. Describe the scenario and the observed result together. Explain which claim that supports and name any consequential uncertainty beside it. The same principle applies to a manual check, a screenshot, a benchmark, or an unusual result from CI. A command log alone leaves that reasoning to the reader.

Distinguish a check someone performed from instructions for trying the change. Keep supplied results attributed when you did not observe them. A regression test in the diff shows the case it covers. A mock, an earlier revision, or a timing from one workload supports a narrower conclusion than a live check of the current path. Mention the limit when it affects the review decision. Skip generic testing disclaimers.

## Finish the draft

Read the opening on its own. Would the reviewer know what success looks like? Then check that each remaining detail adds a reason, a consequence, evidence, or a question the reviewer can answer. For examples of how much to say, see [sample descriptions](references/examples.md).

Draft in chat or publish as requested. For an authorized remote edit, recheck the base, head, and existing body, preserve concurrent edits, and verify the saved text. Follow the applicable disclosure instructions. Call out any unresolved factual question or visible placeholder in the handoff.
