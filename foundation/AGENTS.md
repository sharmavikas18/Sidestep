# Working agreement

## Start with the scope

Read [README](README.md), [the current brief](AI_CONTEXT.md), [progress](docs/PROGRESS.md) and the relevant [requirement IDs](docs/REQUIREMENTS.md) and [roadmap](docs/ROADMAP.md). Inspect Git status and identify whether you are in the coursework repository or the application checkout. Inspect the relevant source at the recorded revision before describing behavior.

For design work, read [architecture](docs/ARCHITECTURE.md), [technology choices](docs/TECH_STACK.md), [decisions](docs/DECISIONS.md) and [practices](docs/BEST_PRACTICES.md). A new instruction from the project owner can change the plan. Explain any conflict and clarify only decisions that remain ambiguous. Treat examples from other projects as examples.

## Make changes reviewable

- For substantial changes, outline affected requirements, files, alternatives, risks and checks. Ask before expanding scope, switching technologies or adding dependencies unless the owner already authorized the change.
- Keep planning work in the foundation folder. Preserve unrelated changes. Do not merge, publish, rewrite history, remove work or alter system permissions without authorization.
- **Sidestep rule.** Keep gesture recognition independent of macOS output. Never turn a denied permission, a touch outside a valid edge or an ineligible video into another action. Do not record raw touches, typed text, video titles or browser history in diagnostics.
- For a request to enable cloud sync during the local demo, flag the scope change, explain its impact on identity and storage, and establish whether the owner wants a new release decision before implementing it.

## Return evidence

Name changed files and requirement IDs. Distinguish checks actually performed from planned checks. Report failure details and the smallest useful next step. Never infer hardware behavior from a simulated gesture or browser fixture. Update the decision history if a choice changes, then record evidence and remaining questions in the progress log. Keep secrets, private logs, app bundles and generated output out of the ten-file submission.
