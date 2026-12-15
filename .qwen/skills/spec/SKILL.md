---
name: spec
description: Turn a described goal into a GitHub issue with a spec and one lean sub-issue per coherent work chunk. Use when the user wants to plan work, write a spec, create an issue, or break a goal into chunks of work.
---

# Spec

Turn the user's goal into a GitHub issue: a spec plus one sub-issue per coherent work chunk. Invoked as `/spec <goal>` or when the user describes what they want to achieve and asks for a plan or issue.

## Process

1. **Clarify first — always ask before drafting.** Use ask_user_question with 2-4 questions tailored to the goal: scope boundaries, constraints, tech stack or affected systems, acceptance criteria, and anything ambiguous in the request. Skip questions already answered by the invocation text or conversation. If no goal was given, ask what they want to achieve.

2. **Ground in the repo.** Confirm the target repo with `gh repo view`; if the goal names a repo, pass `--repo <owner/repo>`; if the cwd is not a repo, ask where to file. Skim relevant files and `gh issue list --search <keywords>` so the spec is realistic and does not duplicate existing issues.

3. **Draft the spec.** Lean markdown, no filler sections:
   - **Goal** — what done means
   - **Context** — why, current state
   - **Approach** — proposed solution
   - **Out of scope** — explicit non-goals
   - **Acceptance** — how the whole thing gets verified

4. **Divide into chunks.** Coherent, independently verifiable units of work, ordered by dependency. Each chunk gets a title and one scope line. No estimates or per-chunk acceptance criteria unless asked.

5. **Get approval before creating.** Show the draft spec and chunk list. Issues are publicly visible — never run `gh issue create` without the user confirming the draft. Revise on request and re-confirm.

6. **Create the issues.**
   - Parent first: `gh issue create --title "<goal>" --body "<spec>"`; note its number. Pass multi-line bodies via heredoc or `--body-file` to avoid quoting problems.
   - Each chunk: `gh issue create --title "<chunk>" --body "Part of #<parent>"` plus the scope line.
   - Update the parent body with a task checklist: one `- [ ] <chunk title> (#<n>)` line per chunk.

7. **Report.** List the parent issue number/URL and each chunk issue. Offer to start the first chunk if the user wants — never start work automatically.

## Rules

- Ask instead of assuming when the goal, target repo, or scope is unclear.
- Keep everything lean; match the style of recent issues in the target repo when they exist.
- If `gh` is not authenticated or the repo has no issues enabled, say so and offer a local markdown plan instead.