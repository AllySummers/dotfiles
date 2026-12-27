---
name: code-review
description: Review a diff, pull request, or selected code for correctness and maintainability. Use when asked for code review or a cleanup review.
disable-model-invocation: true
---

# Code review

Start a standalone review only when the user invokes `code-review`. An editor-provided reference to this file is context only.

Start with what users should be able to do and what callers rely on. For a named file or function, start there. Follow the actual entry points and check whether callers still get the results and errors they rely on. Read callers and tests from the snapshot being reviewed.

## Choose the comparison

By default, review the net difference between the requested endpoints and report one set of findings. Run Git from the repository root. Use `git --no-optional-locks` for Git reads when the index must stay untouched.

- **Supplied patch.** When asked to review a patch, review the changes it contains. If the user asks for a branch, PR, or ref comparison and supplies a patch for context, use the requested revisions.
- **Two refs.** For a direct comparison of two named snapshots, use `git diff <base> <head> --`. For a PR or a review of what a branch introduces, use `git diff <base>...<head> --` to compare the branch from its merge base.
- **Working tree.** Compare the named base directly to the current files with `git diff <base> --`. Use `HEAD` if no base is named. Use `git ls-files --others --exclude-standard` to include all non-ignored untracked files within the requested review scope. If an untracked path also appears as a deletion, compare its current contents with the base version. Review the resulting state as one change, including the net effect of commits, staged edits, unstaged edits, and new files. For example, “compare the working tree to preview” means `git diff preview --` plus all in-scope, non-ignored untracked files.

Use separate Git layers only when requested. For a staged-only review, use `git diff --cached` and read the index version of a file with `git show :path/to/file` when needed. For unstaged tracked edits, use `git diff` and include untracked files when the requested scope covers them. If asked to review layers separately, label findings with the affected snapshot.

For a diff review, check each suspected bug against the comparison base. Explain how the change introduces the bug, makes an existing bug reachable, or worsens its impact. If the issue already existed and the change leaves its reach and impact unchanged, report it separately as pre-existing only when relevant and explain the connection. If you cannot verify the baseline, say that the origin is uncertain.

## Review the approach and its assumptions

Judge the approach against the intended product behavior. State the assumptions that materially affect correctness or complexity and what supports them. Use the user’s goals, examples, and existing workflows to identify what people rely on, even when it is undocumented. Flag any behavior you’re inferring that would change the recommendation.

Treat a technical choice as mandatory only when the user or project explicitly requires it. If a constraint rules out some options, explain which choices remain open. Check technical details such as concurrency or recovery where they affect the required behavior. For example, after a disconnect, does the user need to see every missed update or just the completed result?

If a questionable assumption drives complexity or the overall approach appears ill-suited, raise it in the review. Explain what requirement the current approach serves, what it costs, and what could be simplified if the assumption changes. Name any required behavior a simpler approach would give up. If the recommendation depends on an unsettled requirement, say how the answer changes under each plausible interpretation.

## Choose the relevant criteria

Read and apply the **Simplify code** criteria in every review, along with the other linked **Review criteria** sections that are relevant. If the host stores skills separately, locate the linked skill by name. Edit files only when the user asks for fixes.

- [Simplify code](../simplify-code/SKILL.md) for names, control flow, abstractions, fallbacks, and refactors that could make the whole change easier to follow.
- [Simplify tests](../simplify-tests/SKILL.md) when tests change or a change in behavior raises a question about coverage.
- [Clarify docs](../clarify-docs/SKILL.md) when prose changes, a documented promise might be stale, or a reader needs guidance.
- [Write better comments](../write-better-comments/SKILL.md) when a comment may mislead a maintainer or a non-obvious constraint needs explaining.

## Report findings

Include all concrete findings in the first review response, including bugs, simplification opportunities, optional refactors, and relevant findings about tests, docs, or comments. Lead with the most consequential finding. Use a short numbered heading for each finding, with one sequence across categories. Keep each number on follow-up, even if findings are reordered or resolved. Give new findings the next unused numbers.

For each finding, give the file and line or symbol, the behavior or maintenance cost you verified, and a concrete improvement. Distinguish bugs from optional improvements.

Recommend the solution that best meets the intended product behavior and explicit constraints. Weigh how well it addresses the underlying cause across affected callers, the risk of regressions, and the cost to implement and maintain it. Prefer the smallest change when the trade-offs are comparable. When recommending a broader change, briefly describe the smallest viable fix and explain what justifies the extra work, such as preventing the same failure in other callers or removing duplicated logic. Respect the requested edit scope even when a recommendation reaches beyond it.

Group findings that have one cause. For example, if a fallback exists only to satisfy a mock, check the real caller before recommending changes to the fallback, the test, or the docs describing it. Give one recommendation that accounts for all three.

Use the terms people use in this project. Skip speculative issues and style preferences with no concrete benefit. If there are no findings, say so briefly. Mention any material limit on what you could verify.
