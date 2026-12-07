---
description: Run the upstream native Open Code Review skill with mise and the requested Git scope
---

## Open Code Review

Use the `open-code-review` skill when the user asks for OCR. Run OCR through `mise x -- ocr` and its PR helper through `mise x -- python3`. For the first review, the user selects their model provider with `mise x -- ocr config provider`.

Use OCR for a commit, a range from its merge base, or the combined workspace diff. Before a branch-range review, verify that its merge base matches the requested comparison. OCR combines staged and unstaged tracked changes and includes untracked files. For a staged-only, unstaged-only, or layered request, explain that scope limit before using a Git-based review.
