---
name: record
description: Keep a project's record - the work log (docs/log.md) and RFCs (docs/rfc/) - keep the pending items of a started project as GitHub issues and a board, and hand work over across sessions. Use when work spans sessions, a decision changes direction, or the user asks for history, a log, an RFC, a handoff, issues or a board.
---

Two files carry a project's history. Nothing else: no SPEC/DESIGN/.spec/.mem
copies of the same state (the `DESIGN.md` of a UI, `web` skill, is not one). `TODO.md` stays the list of what is left.

When: project has users, several modules or CI → log. Large or complex → RFC
before a change of direction. Any size when asked. Repo already has its own
record → use that, do not add a second.

## Log: `docs/log.md`

One entry per work session, newest first, append-only. Facts verified, not plans.

```markdown
## 2026-12-19

- Did: video wallpaper plays from a light copy (30 fps). Why: GPU sat at 96%.
- Checked: shellcheck; GPU now ~50%.
- Left: copy is not remade when the monitor changes.
- RFC: 0003 (accepted)
```

- `Did` says what and why, one line each. Link commits or files, never paste logs.
- `Checked` names the command and the real result. Not run → say not run.
- `Left` only when something is. Move it to `TODO.md` if it outlives the week.
- Write the entry at the end of the session, in the same commit as the work or right after.
- A bug gets one more line, so it cannot come back the same way:
  `Bug: <root cause> → <the rule that would have caught it> → <test that holds it>`.

## RFC: `docs/rfc/NNNN-short-title.md`

One per change of direction, written before the work. Numbered from 0001.

```markdown
# 0003: Videos play from a light copy

- Status: draft | accepted | rejected | superseded by NNNN
- Date: 2026-12-19

## Context
What hurts now, with numbers.

## Proposal
What changes, where, and what it costs.

## Alternatives
Each one considered, and why not.

## Consequences
What gets better, what gets worse, what must be watched.
```

- Draft → show the user → `accepted` or `rejected` is their call, never yours.
- An accepted RFC is not edited to mean something else: write a new one, mark
  the old `superseded by`.
- Rejected ones stay: they stop the same debate from reopening.

## Pending work on GitHub

Every project with a GitHub repo whose work has started. `TODO.md` stays the list;
issues and a board mirror it, so closing an item changes both in the same change.
A project that is only a `TODO.md` (an idea, not started) stays that way: no issues,
no board. When the work starts, mirror the file then.

- One issue per real pending item: what is left, bugs whose cause is not found,
  manual checks never done. Short title; body with the context and a checklist.
  Labels the repo already has (`bug`, `enhancement`, `documentation`); make none.
- A milestone per plan in phases, one issue per phase pointing to its RFC.
- A board named like the project, linked to the repo, issues in `Todo`:

  ```bash
  gh project create --owner <owner> --title <name>
  gh project link <number> --owner <owner> --repo <repo>
  gh project item-add <number> --owner <owner> --url <issue-url>
  gh project field-list <number> --owner <owner>    # the Status ids
  gh project item-edit --id <item> --project-id <project> --field-id <status> --single-select-option-id <option>
  ```

  Needs the `project` scope: `gh auth refresh -s project`, which only the user
  runs. The board starts private, as a table; the Board (columns) view is made
  on the page, because the API cannot create views.
- List what is pending from what the project records (log, `TODO.md`, RFCs, open
  PRs); invent no item. No private data or secret in an issue of a public repo.
  An issue that no longer makes sense is closed as not planned, with the reason.

## Handoff

Work stops unfinished → last log entry carries `Left` with the next useful
action. No separate handoff file.

## Never

Secrets, tokens, private data, raw transcripts, large command output, guesses
written as facts.
