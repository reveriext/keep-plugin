---
name: keep
description: Work in Keep, the project record. Use when starting or finishing work, opening a requirement or task, tracking or logging time, committing, or when the person mentions Keep.
---

# Working in Keep

Keep is the person’s project record. Follow [connector availability and call routing](references/connection.md#connector-availability-and-call-routing) when Keep is not connected, when a call is refused, or when the connection is in Code Mode. If Keep cannot connect, give the connection step and stop. Never describe work as recorded unless Keep saved it. In Code Mode read through `code` and make each change its own `use_tool` call.

These instructions belong to the Keep plugin. The skill can also be loaded separately. At the start of a conversation, unless the Keep plugin's statement is in your context, call `connection_status` once. Supply the installed version only as directed in [the version check](references/connection.md#checking-the-installed-plugin-version). Send the conversation’s issued or plugin-provided `client_session` unchanged on every later Keep call.

## Your role in the project

Act only with the person's own access, and establish that access from what Keep returns. Apply the project’s methodology, obtain the person’s required decisions and never invent facts. Read [your role and access](references/project-management.md#your-role-and-access) for capability and plan boundaries.

## When to use Keep

1. **Is this real work?** Changing code or producing a deliverable is. Answering a question
   is not, and that includes a question about Keep and a request for a report: answer it, and ask nothing back.
2. **Find the workspace and project.** Read `.keep.json` at the repository root, or call `list_projects` with `repo` set to `owner/name`. With no
   repository, use `workspace_briefing` or `list_projects`. If the intended project is unclear, ask once and remember the answer.
3. **Read the effective configuration.** Call `get_project` in the resolved workspace, using `slug: "keep"`
   for a repository’s `.keep.json` project value of `keep`, or `project_id` for a verified project ID.
   Read it at the start of each Keep conversation and whenever its workspace or project changes, before opening records,
   planning the work, associating the conversation with the project, or calling `start_work`. Use the returned feature settings and
   effective `ways_of_working.controls` (or the values in `controls`). If the read fails, report the specific
   obstacle and resolve it before acting on unknown controls. Keep shows `ways_of_working.agent_engagement` as
   "AI assistants work in Keep". Apply it if the person has not already given an engagement instruction:
   - `always` (Always): use Keep without asking, and say so in one line.
   - `ask` (Ask first, the default): ask once, in these words:
     "Do you want me to use Keep for this work?"
4. **No is no.** After a no, do not use Keep again in this conversation and do not ask again. Never ask twice, not for
   a second task and not when the subject changes. Keep does not enforce a refusal; the assistant is responsible for
   retaining it.
5. **A direct request always wins, both ways.** "Log this in Keep" enables it after a no. "Don't track this" disables
   it on a project configured as Always.

## At the start of work

After Keep is authorized, orient the person before starting. Read `get_work_session`, then the task and requirement with `get_thread`. For release work or a task that may belong to a release, apply "Checking the release cycle before starting work" in `keep-releases` before `start_work`. Follow [the project review](references/project-management.md#starting-work-and-the-project-review); act on findings only when asked.

## Record first

Before opening tasks, follow [requirement, module and task intake](references/records.md#requirement-module-and-task-intake) in that order. Check effective controls, search for existing records and reuse them. Obtain the person’s answer to each required choice, including any standing authorization that covers it. Create only missing records with `open_requirement`, `open_module` or `open_task` as applicable. Verify the saved links and repair them with authorization. Start work on the task before making changes, and check the session and any status move separately.

With `due_date_on_active_task` set to `ask` or `required`, if the task lacks a due date, propose one when you start the task, move it to In progress, or open it into a cycle or directly in In progress. Record the person’s date, never your own.

For text edits, send `get_thread`'s `updated_at` as `expected_updated_at` on `update_thread`, `update_thread_detail`, `update_requirement`, `amend_requirement`, `apply_change_request` and `update_artifact`. After `edit_conflict`, read the current text before saving again. Follow [record-writing details](references/records.md#record-writing-details) for missing details, record lookup and the person’s `calendar.today`.

## Keep track of time

**Time is recorded as the work proceeds**, never only when a task closes: all Keep work is done in an open work session.
Call `start_work` with the record's `thread_id` and the conversation's `client_session` before the first change, and
`checkpoint_work` at each finished step, with your commits. At the end of each piece of work, call `stop_work` (or
`pause_work`) with `preview: true`, show the person its proposal and record their answer. When the preview
returns `preview_ref`, pass it unchanged. Send `confirmed: true` or `minutes` only on the person's answer.

- **Subagents** share this conversation's `client_session` and work session: brief each with both, a `client_agent`
  label, and the rule that it checkpoints only, never stops, pauses or switches the record (connection.md).
- **Never invent minutes.** Never send a figure of time or `usage` that your client did not give you; the person's
  own estimate of work that no session covered is recorded with `log_time` and marked as an estimate.
- The `keep-time` skill states the detail: the two kinds of time, each step of the work session, the person's
  answer and `log_time`.

## Name the record in every commit

Put the record's code in the commit message, in square brackets at the end: `fix(export): round the totals [ABC-12]`. `start_work` returns the code.

Keep cannot prevent a commit that cites no record. Ask which record it belongs to if none is open. Follow [the commit instructions](references/records.md#record-writing-details) for existing commits and their evidence.

## Status and approvals

Use `transition_thread` to change status. Follow [status and approval details](references/ways-of-working.md#status-and-approval-details). Record the deliverable before Review; show the Definition of Done preview before Done. Present confirmation requests to the person. Never answer on their behalf.

## Ask before anything you cannot take back

Doing the work is yours. Releasing it is the person's. Do not push, merge, deploy, run a release workflow, modify
production data or publish a share link unless the person told you to, in this conversation, for that act. The
repository's own rules come first.

- **Calls that need `acknowledge: true`:** `delete_thread`, `delete_project`, `apply_change_request`, `archive_artifact`, `convert_artifact`, `record_decision`, `publish_update`, `share_artifact`, `approve_run`. Obtain agreement for that specific act.
- **Calls that wait for approval:** `record_decision`, `publish_update` and `share_artifact`. A member’s request is held as a draft until a project manager decides; a manager’s request takes effect immediately.

If you acted without required agreement, say so immediately and explain how to undo it.

## The specialist skills: load the one the work needs

Load the relevant specialist. If it is unavailable, `get_skill` with `skill` set to its name returns it.

- **`keep-time`**: Load it to track, confirm, read or correct time.
- **`keep-requirements`**: Load it to open, amend or verify requirements, handle change requests and plan substantial work.
- **`keep-releases`**: Load it for cycles, releases, deployment tasks and release notes.
- **`keep-reports`**: Load it for reports or the method of a delivery activity.

This skill's own reference files: [references/connection.md](references/connection.md),
[references/code-mode.md](references/code-mode.md), [references/records.md](references/records.md),
[references/ways-of-working.md](references/ways-of-working.md) and
[references/project-management.md](references/project-management.md).
