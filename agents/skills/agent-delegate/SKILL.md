---
name: agent-delegate
description: Hand a task to an agent session running in ANOTHER project folder and get its reply, so one orchestration chat can drive every project listed in ~/.config/agent-delegate/projects.yaml with that project's own instructions, MCP servers and subagents. Use when the user asks for work that belongs to a specific repo or project other than the current folder, says "ask the <project> agent" / "delegate to <project>", names a tool only that project has, or wants several repos worked in parallel from one conversation. Works from Claude Code and opencode.
---

# agent-delegate

Each project keeps its MCP servers, instructions and subagents in its own folder. Rather than load them here,
run the task in a session started **in that folder** with the `agent-delegate` CLI (`~/.local/bin/agent-delegate`) and relay
its answer. Projects and what they can do are listed in `~/.config/agent-delegate/projects.yaml`.

## Steps

1. **Pick the project.** Run `agent-delegate projects`. It prints each project's `can:` line, its MCP servers and
   subagents per client, and the Claude sessions already running there. Pick the one whose `can:` line or
   servers fit the request. If none fits, or more than one could, ask the user. Do not guess. A feature that spans
   repos is one `send` per repo, each with its own self-contained task.
2. **Send the task.** Run `agent-delegate send <project> - <<'EOF' … EOF` (quoted heredoc: no escaping). Write the
   task so it stands on its own: the other session has none of this chat's context. Include names, branches,
   dates, issue ids and the output you want, for example "list as: sender, date, subject".
   - Either client can delegate to the other. Add `--via opencode` or `--via claude` if the user asks for one, or if
     the default client is unavailable (quota, sign-in) and the other is enabled on that machine. Otherwise the
     project's `via` applies; `auto` (the default for new projects) picks the harness invoking the CLI — Claude Code sets
     `CLAUDECODE`, opencode sets `OPENCODE` — falling back to claude from a plain shell or cron.
   - **Pick the mode before sending** (see §Modes). The project's `mode` applies by default. If the task needs
     more than that (for example writes in a `read` project, or commands in an `edit` one), ask the user once,
     before sending, then pass `--mode`. Do not send first and ask after the refusal.
   - Add `--new` to start a fresh conversation. By default it resumes the last one **this chat** had with the
     project, so follow-ups ("and the one before?") keep their context. Other chats have their own; to continue one of
     theirs, use `--session`. If the follow-up lands in another session (read to write, or another client), the
     previous task and reply are passed along automatically: no need to repeat the findings.
   - Long tasks: in Claude Code run it with `run_in_background`, and you are notified when it ends. In opencode
     pass a shell timeout of 600000 ms (its default wait is 2 minutes) and wait. Never poll.
   - Parallel sends to one project are safe: while one run holds this chat's conversation, another starts its
     own session (and worktree, branched from the default branch, so it does not see the first run's changes).
     That extra session is not remembered. Writes to a non-git project wait in line instead.
   - **Choose per task when the project is busy:** pass `--queue` if the task depends on or continues the running
     one (it waits, then resumes that conversation and worktree); leave it out if the task is independent. Run
     overlapping sends as background commands, since a queued one can outlast the Bash timeout. With several
     queued at once the order is not guaranteed, so put ordered steps in one task.

   - **Supervise** with `agent-delegate status [project]`: recent runs with run id, state (running, done, failed,
     died), session, branch and task. `--session <id>` follows up on one of them, including a parallel or nested run.
   - **Lost a reply** (interrupted, compacted)? `agent-delegate show <run id|session>` prints the full task and reply.
     A project with `keep_replies: false` in the yaml stores neither and gets no hand-off: use it where replies can
     carry secrets.

3. **Relay the reply.** Every task automatically asks the target to end with the result, how to check it and what is
   still open, and to save durable facts to mem0. The reply goes to stdout. A status line `[project via client, session id, new|resumed]`
   goes to stderr. A non-zero exit means the remote agent reported an error or could not run. Say so; do not
   invent an answer. Check claimed commits and branches with `git -C <worktree> log` before reporting them as done.
   A `[agent-delegate: refused in this run]` block lists what a Claude run was not allowed to do: report it.

## Modes

| Mode | Claude (`claude -p`) | opencode (`opencode run`) |
|---|---|---|
| `read` | only `claude_allow` + project settings; anything else is refused | agent `agent-delegate`: reads; edit/shell/subagents refused |
| `edit` | `acceptEdits` + routine git/read commands (`EDIT_SHELL`) | agent `agent-delegate-edit`: file edits + `EDIT_SHELL` only |
| `auto` | `--permission-mode auto`: the auto-mode classifier decides | agent `agent-delegate-auto` + `--auto`: every ask approved |

Each project's default and cap are in the yaml; `agent-delegate projects` prints them.

- `--allow` works only with `--via claude`.
- **Hard deny list in every mode** (`DENY_SHELL` in the script): `rm -r`, `sudo`, pushes to
  main/master, `git reset --hard`, `git clean`, `kubectl delete`, `helm uninstall`, `docker rm`, and more. It
  holds inside chained commands (`a && b`). Tested 2026-12-10: without it, the classifier ran `rm -rf` and a force
  push because the task asked for them. **The task text counts as the user's request, so whatever you write in
  it is pre-authorized in `auto`.** Only write what the user actually asked for.
- `max_mode` in the yaml caps `--mode`. A nested hop never exceeds its caller's mode.
- Force pushes to branches other than main/master are allowed by default (user's choice, 2026-12-13); the git hook
  checks the target ref, so no push form reaches main/master.
- **Per-machine limits:** `_settings` in the yaml picks the clients in use (`clients`), adds to the deny list
  (`deny_shell`, for example force pushes) and removes commands from `edit` mode (`edit_shell_exclude`). It can only
  tighten the built-in limits. Read it before assuming a command is allowed here. Never edit it on your own.
- **Worktrees (enforced):** in `edit`/`auto` on a git project, `agent-delegate` creates
  `<project>/.claude/worktrees/delegate-<project>-<stamp>` on branch `delegate/<project>-<stamp>`, from the fetched
  default branch, and runs the session there (`/.claude/worktrees/` is added to the repo's `.git/info/exclude`). The status line prints both. Resuming reuses that worktree;
  `--new` makes a new one. Worktrees are never removed automatically, because they may hold work: clean up merged
  ones with the worktree or git cleanup skill, if there is one. Guards:
  - **Claude:** a PreToolUse hook (`~/.local/share/agent-delegate/edit-guard`, passed via `--settings`) refuses
    file edits outside the worktree.
  - **opencode:** `external_directory` is denied.
  - **git:** commits outside the worktree or on main/master, and pushes to main/master, are refused by
    `~/.local/share/agent-delegate/hooks`, installed per process through `GIT_CONFIG_*`. It then chains to the
    repo's own hooks, including husky.
  - **Deny list:** also blocks tampering: `GIT_CONFIG_*`, `core.hooksPath`, `--no-verify`, `git worktree remove`.
  - **Not covered:** shell commands that write into the main checkout (`sed -i`, `>`) are left to the
    classifier in Claude and are not blocked in opencode `auto`.
  - Non-git projects run in place.
- opencode refuses subagents, Code Mode, new or prompted sessions, automations and its worktree tools in every mode:
  whatever they start runs under its own rules, without the deny list.
- MCP tools follow the project's own rules in every mode. In opencode `auto`, a project MCP rule set to `ask`
  is approved, so projects with live mail, site or vault tools should have `max_mode: read`. A project `.mcp.json`
  server never approved interactively is unavailable to headless Claude: run `claude` in that folder once.

## Remote projects

An entry with `host:` runs on that machine: `send` calls the remote `agent-delegate send <remote> --mode <mode> -`
over ssh, with the task on stdin. The remote machine's own projects.yaml, `_settings`, `max_mode`, worktrees, guards
and remembered conversations apply; the status line comes from there, and so do the paths in it. `forget`,
`--session` and `status <project>` are forwarded too. `projects` does not list the remote's MCP servers or sessions. Exit 1 with "ssh to … failed" means the
machine is unreachable or wants a new login: say so. Do not add other remote projects unless the user asks.

## @-mentions

`agent-delegate agents` generates one shortcut per project from the yaml:
- **Claude Code:** a relay subagent, `~/.claude/agents/<project>.md`, used as `@agent-<project> …`. It runs
  `agent-delegate send` in the project's default mode and never passes `--mode` or `--allow`. Relays are for
  explicit @-mentions only; otherwise run `agent-delegate send` yourself, which saves a hop.
- **opencode:** a command, `~/.config/opencode/commands/<project>.md`, used as `/<project> …`. The current
  agent runs `agent-delegate send` itself, with no relay in between.

Both are for the **user** to type. As an agent, never invoke them yourself (no `opencode run "/<project> …"`):
run `agent-delegate send <project> "<task>"` in the shell.

After editing the yaml, run `agent-delegate agents` again. Hand-written files with the same name are never
overwritten.

## Nesting

A delegated session loads its project's subagents, and the same user-scope skill and shortcuts. So it can delegate again.
- **Claude:** project subagents (Agent tool) work, under the same mode. A nested `agent-delegate send` is a Bash
  call: allowed in `edit` (it's in `EDIT_SHELL`) and `auto`; in `read` it needs
  `--allow 'Bash(agent-delegate send:*)'` on the outer call.
- **opencode:** the mode agents allow `agent-delegate send` for nesting. Subagents are refused.
- **Mode never rises:** a nested hop runs at most at its caller's mode (`AGENT_DELEGATE_MODE`).
- **Loop guard:** each hop exports `AGENT_DELEGATE_CHAIN`. A project can't appear twice in a chain (counting the
  caller's own folder, deepest match), and chains stop at 2 hops. Nested hops always start a fresh conversation and are not
  remembered.

## Rules

- The project's `mode` is the standing permission. Going above it needs the user's OK for that call: `--mode`,
  or `--allow <tool>` for one specific tool (for example one MCP write in a `read` project: send an email, edit
  a post). Never widen `mode`, `max_mode` or `claude_allow` in the yaml on your own.
- Never put secrets in a task. The remote session reads its credentials from its own config.
- Do not delegate to the project you are already in: do the work here.
- Delegated sessions never push or open PRs unless the task says so, and the task says so only when the user asked.
- `agent-delegate send` never touches the user's own running sessions (the `session:` lines). If the user wants a
  specific running Claude session, use SendMessage to it by name instead (Claude Code only).
- New project: add an entry to `~/.config/agent-delegate/projects.yaml` (`path`, a concrete `can:`, `via`
  (claude | opencode | auto), `claude_allow`, `mode`, `max_mode`) only when the user asks.
