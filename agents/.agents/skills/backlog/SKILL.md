---
name: backlog
description: Work through all pending items (GitHub issues, else TODO.md) one after another without stopping to ask - analyze, plan, implement, test, commit, push, wait for CI, next. User-invoked only.
disable-model-invocation: true
---

# Backlog

Invoking this skill is the request to commit and push each item to the work
branch (`dev`), for the whole run. It covers nothing else: no merge to
`master`, no tag, release or deploy, no force-push.

Arguments, if any, narrow the list (`/backlog label:bug`, `/backlog 12 14`).

## Start

1. List the items: `gh issue list --state open --limit 200`, else `TODO.md`.
2. Drop the ones already done on the work branch (`Closes #N` in
   `git log origin/master..dev`): they stay open until `master` gets them.
3. Keep them in the session's task list, ordered: blockers and bugs first.
4. Say the order in a few lines and begin. Do not wait for a reply.

## Each item

1. Analyze: read the issue and the code it touches.
2. Plan: a few lines, in the chat. No approval needed.
3. Implement, with its docs.
4. Verify with the project's check command.
5. Commit that item alone (`Closes #N`), push.
6. Wait for CI (`gh run watch --exit-status`, in the background). Red: fix, push
   again; three tries, then park it.
7. Start the next item in the same turn.

## Never ask "shall I continue?"

Do not end the turn, report progress and wait, or offer to go on while an item
is left. A finished item, a long run or a full context is no reason to stop.
Routine choices: decide from the repository, note it in the commit body.

## Park, do not stop

An item that needs my decision (product choice, credential, cost, destructive or
irreversible step) is parked: comment on the issue what is needed, then go on.

## Stop only when

- nothing is left but parked items, or
- the work branch itself is broken and every item depends on it, or
- a permission was denied that every item needs.

End with: done (commit per item), parked (what I must decide), not verified.

After a context compaction, do Start again and go on.
