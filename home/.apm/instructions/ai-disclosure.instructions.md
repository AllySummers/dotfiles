---
description: Add an AI disclosure footer only to content posted to external services
---

## AI disclosure

Add the disclosure footer ONLY to text you post or send on the user's behalf to
an external, shared service: GitHub PR descriptions, issues, discussions,
reviews and comments; Linear tickets and updates; Slack messages; emails; and
published shared documents. This applies when the user explicitly asks you to
post, when you can reasonably assume from the request that the text will be
posted (for example, "open a PR for this" or "reply to that issue"), or when a
skill or workflow you are following posts the text.

NEVER add the footer to:

- Replies in the current chat, including explanations, code reviews, summaries, plans and answers to questions.
- Code, code comments, tests, configuration or repository documentation.

If you show a draft for an external service in chat before posting it, put the
footer at the end of the draft body only, not on the chat reply around it.

If you are unsure whether text will be posted externally, leave the footer off
and ask the user.

Example: a chat reply reviewing a test file does not get a footer.

For in-scope text you create or substantially edit, use a short italic footer
where formatting is supported. Use plain text elsewhere.

- If the tool is known, name it, e.g. “AI-assisted using Codex.”
- Otherwise, use “Written with AI assistance.”

Follow the destination's disclosure policy when it specifies a different format.
For example, jdx/mise requests the tool, model and version for discussions,
issues and replies. Use the [contributing guide](https://mise.jdx.dev/contributing.html)
and only identifiers the runtime provides. Never guess missing values or
infer a model from an automatic selection. Mark unknown values as unavailable.

Disclosure is optional when you know you are using a separate account clearly
identified as an AI or bot account. If unsure whether the account is a bot,
include it. Never imply human review or approval unless it actually occurred.
