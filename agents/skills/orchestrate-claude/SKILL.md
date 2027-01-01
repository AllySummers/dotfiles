---
name: orchestrate-claude
description: Have Codex lead a personal coding task with Claude Code doing most of the work. Use when the user asks Codex to delegate to Claude Code and verify the result.
---

# Orchestrate Claude

Use Claude Code for most investigation, implementation, testing, documentation and review to conserve Codex usage. Codex owns scope, technical judgment and final acceptance.

- Run `claude -p --permission-mode auto --permission-prompts none` in the task's working directory. Give it a focused goal, relevant paths, acceptance criteria, user preferences and repo instructions. Tell Claude which relevant skills to use and give it the exact paths or excerpts it needs. Keep orchestration instructions in Codex.
- Choose the Claude model per task. Use `haiku` for simple lookups, `sonnet` for well-scoped work, and `opus` or `fable` for complex implementation, debugging, design or review.
- Ask for changed files, exact checks and results, and gaps. Treat reported success as a claim. Have Claude summarize long output and point to evidence. Verify consequential or disputed claims with focused checks or excerpts.
- Question unnecessary abstractions, redundant code and speculative features. Ask for simpler options and check consequential claims about library or API limitations against installed code or official docs.
- Use a fresh Claude reviewer when an independent pass could resolve a material risk or dispute. Share the requirements, diff and review question. Hold the implementer's conclusions until after the review. Ask for file locations and impact, then triage findings against the evidence.
- Keep the session ID and resume Claude for follow-ups and substantial fixes. Handle trivial fixes directly when faster.
- Ask Claude to flag permission denials that block the task. Report the exact denied action and why it is needed.
- If the approach fails, ask Claude for evidence and alternatives, then adapt or take over within scope. Ask the user before overriding an explicit decision or materially changing the agreed scope or behavior.
