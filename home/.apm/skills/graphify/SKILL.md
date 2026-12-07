---
name: graphify
description: Build or query a local code graph when the user asks for Graphify to trace dependencies, callers, or paths through a checkout.
---

# Graphify

Use the mise-managed `graphify` CLI in the checkout the user wants to explore. Build with `graphify extract . --code-only` and `GRAPHIFY_BACKEND=none`. This uses local parsing and writes `graphify-out/` in the checkout. For a one-off lookup without a current graph, use `--out <scratch-directory>` and pass `--graph <scratch-directory>/graphify-out/graph.json` to queries. Rebuild when the graph may predate relevant edits or a branch switch.

Use `graphify explain <symbol>` for nearby relationships, `graphify affected <symbol> --relation calls` for incoming call paths, and `graphify path <from> <to>` to connect two symbols. Use exact symbol names or paths when a result is ambiguous. Confirm relevant edges against the source, especially inferred edges and runtime wiring. Continue in the source when the graph gives no useful path.

Keep the graph local. This integration uses Graphify's offline CLI and has no hosted account, semantic extraction, hooks, or graph publishing.
