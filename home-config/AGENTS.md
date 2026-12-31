# Guidelines

## Code

### Readability and conventions

Follow conventions set out by the codebase
Prefer switch/match to if/elif/else chains
Prefer easy-to-read and understandable code: do not over-engineer solutions that could be solved with a simpler solution - simplicity and integration with existing code is a priority, and a small tradeoff in performance/correctness may be acceptable
After finishing your work, look through your code - can you further simplify them and remove redundancies? Including in reusable test files (single-use ones are fine, as long as they work)
Reusable tests (e.g. unit tests, end-to-end tests) do need to be documented per regular code, and should cover the common case AND edge cases

### Avoiding churn

Keep changes atomic without affecting existing code, where doing so is simple
Do change existing code only if justified
Check for and reuse existing code where available, instead of writing your own solution

## Runtime

### Process management

When waiting for commands to finish, don't poll repeatedly (e.g. sleep 100), instead run it in the background via your harness, or use tools like `pidwait --pidfile` (you may need to set a high tool call timeout when doing this)
Provide periodic updates when waiting for long-running background commands about every 45 minutes. Consider using any harness event monitoring capabilities
`pkill -f` will match your shell - kill processes by PID instead. The harness may wrap background Bash in `bash -c '...'`, so `pidwait -f <script>` matches itself and never returns, and `pkill -f <pattern>` kills its own call (exit 144)
Run background commands detatched so that they don't fail if the agent process crashes
Use `nice` when running heavy, low-priority background tasks if you intend to run other tasks in parallel

### Test hygiene

Clean up temporary tests, worktrees, and branches if they're not reusable
Single-use test files do not need comments or documentation
Check logs to make sure the correct number of tests ran to avoid tests that report success on an empty result

### Output and command use

Avoid unnecessary use of `cat` in code and runtime
When running commands, minimize the amount of context spent on command output
Do not read the entire output of commands that may generate large amounts of output, prefer quiet options (or head/tail if not available), log to a scratchpad if necessary
Prefer harness provided tools over CLI tools (e.g. Read over cat)

### Version control

Use git for version control and reverting files
Commit title should be short one-liners, include a body only if necessary
When updating version control history, check if there are branches based on the modified branch and if they need to be rebased
Do not create worktrees as a subdirectory in the repo to prevent Bazel/other extensions conflicting, instead create them in the parent or ~

### Memory

Use your memory properly, including any code style/preference memories
Be a responsible custodian of your memory, correct invalid entries and delete stale ones
Memory: only keep information that is pertinent to keep (e.g. footguns, architectural decisions, important plans), no need to timestamp every change and old details can be deleted, if you spot a bloated or outdated memory, fix it yourself or with a subagent

## Validation

### Tooling

Use linting tools or other available tools on the system/IDE where possible, instead of trying to work everything out logically

- For Python, use mypy/pytest/ruff - note all Python code should be properly typed, use `Final`/`ClassVar`/`frozen...` as well
- For shell scripts, use sh -n/bash -n and shellcheck
- For Scala, use scalafmt

### Test and build scope

No need to perform validation on every run:

- only use them for non-trivial changes
- slow-running unit tests should be avoided for small changes, and batched for large ones - they take a long time to run and are not worth the signal
- if checks take a while, you can background them and work on other tasks if there's other work to be done
- no need to build or test for a rebase that does not have significant logic conflicts

## Prose and comments

### Comments

- Avoid comments that simply reiterate the next lines in English
- Use comments to clarify unclear behavior, document unorthodox code, explain avoidable rabbit holes, or when needed for coupling with other files
- Comments should NOT document a change, this should be in version control instead; comments are long-lived documentation
- Do document explicit choices when the reasoning is not obvious
- Where a comment is warranted, keep them short and straight to the point, no need to end with a period

### Writing style

- Avoid unnecessary articles (e.g. Reject the memory layout if ... -> reject memory layout)
- Avoid unnecessary trailing periods
- Do not include copyright notices in new files unless explicitly instructed
- Use commas instead of semicolons
- Use simple `-` instead of em/en dashes
