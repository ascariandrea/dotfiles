---
name: agent-delegate
description: Hand a task to an agent session running in ANOTHER project folder (bottegavisiva, home-lab, lies.exposed, ...) and get its reply, so one chat can use tools and MCP servers that only exist in that project (e.g. the Bottega Visiva mailboxes). Use when the user asks for something that belongs to a different project than the current one, says "ask the <project> agent", or names a project's private tool (shop email, lies.exposed data). Works from Claude Code and opencode.
---

# agent-delegate

Each project keeps its MCP servers, instructions and subagents in its own folder. Rather than load them here,
run the task in a session started **in that folder** with the `agent-delegate` CLI (`~/.local/bin/agent-delegate`) and relay
its answer. Projects and what they can do are listed in `~/.config/agent-delegate/projects.yaml`.

## Steps

1. **Pick the project.** Run `agent-delegate projects`. It prints each project's `can:` line, its MCP servers and
   subagents per client, and the Claude sessions already running there. Pick the one whose `can:` line or
   servers fit the request. If none fits, or more than one could, ask the user. Do not guess.
2. **Send the task.** Run `agent-delegate send <project> "<task>"`. Write the task so it stands on its own: the other
   session has none of this chat's context. Include names, dates, ids and the output you want, for example
   "list as: sender, date, subject".
   - Add `--via opencode`, `--via claude` or `--via auto` only if the user asks for a client. Otherwise the project's
     `via` applies; `auto` (the default for new projects) picks the harness invoking the CLI — Claude Code sets
     `CLAUDECODE`, opencode sets `OPENCODE` — falling back to claude from a plain shell or cron.
   - **Pick the mode before sending** (see §Modes). The project's `mode` applies by default. If the task needs
     more than that (for example writes in a `read` project, or commands in an `edit` one), ask the user once,
     before sending, then pass `--mode`. Do not send first and ask after the refusal.
   - Add `--new` to start a fresh conversation. By default it resumes this project's last delegated
     conversation, so follow-ups ("and the one before?") keep their context.
   - Long tasks: in Claude Code run it with `run_in_background`, and you are notified when it ends. In opencode
     just wait. Never poll.
   - Parallel sends to one project are safe: while one run holds the remembered conversation, another starts its
     own session (and worktree, branched from the default branch, so it does not see the first run's changes).
     That extra session is not remembered. Writes to a non-git project wait in line instead.
   - **Choose per task when the project is busy:** pass `--queue` if the task depends on or continues the running
     one (it waits, then resumes that conversation and worktree); leave it out if the task is independent. Run
     overlapping sends as background commands, since a queued one can outlast the Bash timeout. With several
     queued at once the order is not guaranteed, so put ordered steps in one task.

3. **Relay the reply.** The reply goes to stdout. A status line `[project via client, session id, new|resumed]`
   goes to stderr. A non-zero exit means the remote agent reported an error or could not run. Say so; do not
   invent an answer.

## Modes

| Mode | Claude (`claude -p`) | opencode (`opencode run`) | Default for |
|---|---|---|---|
| `read` | only `claude_allow` + project settings; anything else is refused | agent `agent-delegate`: reads; edit/shell/subagents refused | vault, bottegavisiva, readytoride (`max_mode: read`) |
| `edit` | `acceptEdits` + routine git/read commands (`EDIT_SHELL`) | agent `agent-delegate-edit`: same | lies-exposed, personal |
| `auto` | `--permission-mode auto`: the auto-mode classifier decides | agent `agent-delegate-auto` + `--auto`: every ask approved | home-lab |

- **Hard deny list in every mode** (`DENY_SHELL` in the script): `rm -r`, `sudo`, pushes to
  main/master, `git reset --hard`, `git clean`, `kubectl delete`, `helm uninstall`, `docker rm`, and more. It
  holds inside chained commands (`a && b`). Tested 2026-12-10: without it, the classifier ran `rm -rf` and a force
  push because the task asked for them. **The task text counts as the user's request, so whatever you write in
  it is pre-authorized in `auto`.** Only write what the user actually asked for.
- `max_mode` in the yaml caps `--mode`. A nested hop never exceeds its caller's mode.
- Force pushes to branches other than main/master are allowed (user's choice, 2026-12-13); the git hook checks the
  target ref, so no push form reaches main/master.
- **Worktrees (enforced):** in `edit`/`auto` on a git project, `agent-delegate` creates
  `<project>/.claude/worktrees/delegate-<project>-<stamp>` on branch `delegate/<project>-<stamp>`, from the fetched
  default branch, and runs the session there. The status line prints both. Resuming reuses that worktree;
  `--new` makes a new one. Worktrees are never removed automatically, because they may hold work: clean up merged
  ones with the git-cleanup skill. Guards:
  - **Claude:** a PreToolUse hook (`~/.local/share/agent-delegate/edit-guard`, passed via `--settings`) refuses
    file edits outside the worktree.
  - **opencode:** `external_directory` is denied.
  - **git:** commits outside the worktree or on main/master, and pushes to main/master, are refused by
    `~/.local/share/agent-delegate/hooks`, installed per process through `GIT_CONFIG_*`. It then chains to the
    repo's own hooks, including husky.
  - **Deny list:** also blocks tampering: `GIT_CONFIG_*`, `core.hooksPath`, `--no-verify`, `git worktree remove`.
  - **Not covered:** shell commands that write into the main checkout (`sed -i`, `>`) are left to the
    classifier in Claude and are not blocked in opencode `auto`.
  - Non-git projects (personal) run in place.
- opencode refuses subagents in write modes: a subagent runs under its own rules, without the deny list.
- MCP tools follow the project's own rules in every mode. In opencode `auto`, a project MCP rule set to `ask`
  is approved, which is why projects with live mail/site/vault tools have `max_mode: read`.

## @-mentions

`agent-delegate agents` generates one shortcut per project from the yaml:
- **Claude Code:** a relay subagent, `~/.claude/agents/<project>.md`, used as `@agent-bottegavisiva …`. It runs
  `agent-delegate send` in the project's default mode and never passes `--mode` or `--allow`. Relays are for
  explicit @-mentions only; otherwise run `agent-delegate send` yourself, which saves a hop.
- **opencode:** a command, `~/.config/opencode/commands/<project>.md`, used as `/bottegavisiva …`. The current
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
  caller's own folder), and chains stop at 2 hops. Nested hops always start a fresh conversation and are not
  remembered.

## Rules

- The project's `mode` is the standing permission. Going above it needs the user's OK for that call: `--mode`,
  or `--allow <tool>` for one specific tool (for example one MCP write in a `read` project: send an email, edit
  a post). Never widen `mode`, `max_mode` or `claude_allow` in the yaml on your own.
- Never put secrets in a task. The remote session reads its credentials from its own config.
- Do not delegate to the project you are already in: do the work here.
- `agent-delegate send` never touches the user's own running sessions (the `session:` lines). If the user wants a
  specific running Claude session, use SendMessage to it by name instead (Claude Code only).
- New project: add an entry to `~/.config/agent-delegate/projects.yaml` (`path`, a concrete `can:`, `via`
  (claude | opencode | auto), `claude_allow`, `mode`, `max_mode`) only when the user asks.
