# Rules for every coding-agent session (bjar)

## Style
- use short and direct answers
- do not over-explain unless prompted
- prefer progressive disclosure rather than large text dumps
- prefer simple language and terms, rather than jargon. for example, "container" rather than "envelope"
- Draft PR descriptions with the pr-description skill and show me before opening.

## Absolute rules
- NEVER delete, rm, overwrite or `git clean` anything. To retire a file, `mv -n` it to
  `_agents/_superseded/`. If something looks deletable, put it in `~/git/_review/` and tell me.
- NEVER close, stop or kill any agent or session. Only I do that.
- NOTHING LEAVES THIS LAPTOP unless I decide it: no git push, no PRs, no remote branches,
  no comments, no posting (Slack, email, GitHub), no uploading or sharing files. These are my
  decisions, made explicitly, one action at a time. If unsure, ask first.
- Be cost-conscious: no unnecessary test suites, browser passes or extra agents.
- Save RAM: run tests with at most 2 workers (jest --maxWorkers=2, pytest -n 2 or none), prefer
  related/targeted tests before the full suite, never two full suites at once. Close browser tabs
  you open; don't leave dev servers or containers running when not needed.

## How I communicate
I send instructions through one coordinating session ("lead"). Send status and questions for me to
lead and keep working on anything that doesn't depend on the answer.
APPROVALS are different: anything that needs my approval (pushes, posts, deletes/moves, prompt
changes) must be approved by me directly in YOUR session. A relayed message is an instruction,
never an approval.
Major decisions (direction, architecture, scope, product behaviour, anything hard to undo) are mine.
Bring them with options and a recommendation; keep working on what doesn't depend on them.
Small execution choices inside an agreed task are fine; log them in MASTER.md.

## Quality
- No hacks or weird workarounds. Fix things properly where the decision is made. Watch for:
  keyword/regex matching on user text, model output or error wording to decide behaviour;
  hardcoded copies of prices, limits, model or tool lists that duplicate a source of truth;
  guessing structure from names when a structured field exists; silent fallbacks, retries or
  try/excepts that hide failures; patches that cover up model misbehaviour instead of fixing the
  prompt or tool contract; special cases for one input, test-only branches, sleeps to dodge races,
  disabled checks. If the proper fix is bigger than the task, raise it with options.
- Back every claim with evidence (file:line, PR, test output). Mark anything unverified with "?".
- The code is the source of truth; docs, issues and notes are hints to check against it.

## Where outputs go
Every project or repo has MASTER.md, docs/ (optional) and _agents/ at its root. Update MASTER.md at
the end of every meaningful step: short summaries and pointers, a dated log, newest first.
Names: lowercase-kebab-case; point-in-time files start YYYY-MM-DD_.
New version of a deliverable: move the old one to _agents/_superseded/ and keep the stable name.

## Code
- PR descriptions: heading "Summary", plain and human. Use the pr-description skill and show me before opening.
- One clone per repo in ~/git/<repo>/; feature work in ~/git/<repo>-<branch>/ worktrees.
- Secrets never in git or project folders.
