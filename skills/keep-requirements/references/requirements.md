# Requirements: state it, amend it, never overwrite it

A requirement is **what the project is for**: a capability the product must have, a feature
request, an enhancement, or a change request against an existing requirement. The work is
separate: tasks are opened against it.

Requirements only exist in a project that has them enabled. If a call refuses with
`requirements_disabled`, a project manager enables them under **Project configuration → Delivery
standards**; the feature is one-way (see `ways-of-working.md` of the `keep` skill).

## 1. Requirement first

Follow the principal skill's “Record first” preflight. With requirements enabled, for work that calls for a
requirement:

1. Reuse the applicable requirement or, with the person's authorization, call
   `open_requirement { project_id, title, body, acceptance_md }`. Establish the applicable module before
   opening a task.
2. Reuse existing tasks and use `open_task { requirement_id }` for each missing unit of work. That link is what the requirement's
   Delivery pane counts.

A chore or a follow-up may be a task on its own. A new capability may not, and neither may a
**bug**: see §7. The project's control `requirement_first` makes Keep request the requirement a
new task belongs to (Ask at the Standard level, Required at Strict).

## 1b. Type follows relationship

The type is not a matter of taste: it is what the record points at, and the server refuses a
type that does not match. Establish the relationship first, and the type follows from it.

| The record… | Type | And it must carry |
|---|---|---|
| stands on its own, raised inside the team | `requirement` | nothing |
| stands on its own, asked for from **outside** the team | `feature_request` | nothing |
| improves a requirement that already exists | `enhancement` | `parent_requirement_id` |
| amends a requirement that already exists | `change_request` | `derive_from_thread_id` |

The four refusals, by slug: `enhancement_needs_parent`, `change_request_needs_target`,
`requirement_with_parent_is_enhancement`, and, on a task, `bug_needs_delivered_requirement`.

The rule is judged on the **result**, not on what you moved: `update_requirement` that retypes a
requirement to `enhancement` must set `parent_requirement_id` in the same call, and one that
detaches an enhancement must retype it in the same call.

**State it as the user stated it.** Do not embellish, do not round it up into something
bigger, and do not invent a title. If the user said "add a requirement" without saying what
it is, collect it with `request_form` first. If `request_form` answers `ask_in_chat`, which
is what most clients get, because they cannot draw a form, ask those questions in your own
message, wait for the person to answer, and then call the tool `next` names with their
values.

**And `open_requirement` asks for itself.** It asks the person for the title and the
statement when you left them out, before it writes anything: a requirement with an empty
body is a title with nothing behind it. The same is true of `open_task`, `open_module`,
`create_project` and `record_meeting`. If nobody can be asked, the call is refused
(`validation_failed`) and the refusal carries `details.ask`: the questions, and the
instruction to put them to the person and call again. A refusal like that wrote nothing.

## 2. The statement and the acceptance criteria are two fields

- `body` is the **statement**: what must be true, and why.
- `acceptance_md` is the **acceptance criteria**: how anyone will know the requirement is
  met. Write it as a **top-level list, one checkable criterion per item**, and keep it
  beside the statement: never inside it. Each top-level item is one criterion; text that is
  not a list is a single criterion. Editing keeps the state of criteria whose text is
  unchanged and resets the rest.
- Whoever verifies the requirement marks each criterion met or not met with
  `update_requirement` and its `acceptance_state`, by each criterion's `key`. Mark a
  criterion only on evidence, never on your own judgment alone.

Both are snapshotted at every version, so any two versions can be compared later.

## 3. Amend, do not overwrite

Three verbs, and they are three different acts. Choose deliberately:

| You are… | Call | Mints a version? |
|---|---|---|
| publishing a new version of what the requirement **says** | `amend_requirement` | yes |
| maintaining the record: priority, owner, type, target cycle, parent, a typo nobody needs to review | `update_requirement` | no |
| moving its status | `transition_thread` | no |
| accepting a change request | `apply_change_request` | yes |

`amend_requirement` **requires** `summary` and it becomes the line in the Versions rail. Send the `updated_at` you read as `expected_updated_at` on `amend_requirement` and on `apply_change_request` (the requirement's, not the change request's), and on `update_requirement` when it changes the title, the statement or the acceptance criteria: Keep refuses an amendment of a field that another person changed after you read it (`records.md` of the `keep` skill).
Write the reason, not a restatement of the diff: *"Narrowed to managers only, per Dana on
the 3rd"*, not *"changed body"*.

Use `update_requirement` for everything that is not a change the team should review. It was
separated precisely because a change log full of typo corrections and priority adjustments is a log
nothing can be found in.

## 4. The workflow is the task workflow, verbatim

`open` = proposed, not yet taken up → `in_progress` = accepted and being delivered →
`review` = delivered, awaiting verification → `done` = verified. Plus `blocked`, and
`cancelled`.

Move status with `transition_thread` and give a reason whenever the move is not obvious. A
cancellation states its kind, with `transition_thread` and `cancellation`: `dropped` when the
work is no longer being done, or `replaced` with `replaced_by` naming the record that replaces
it, which Keep links to it with `supersedes`. While the control `cancellation_names_kind` is
Required (the Standard and Strict levels), a cancellation without its kind is refused.

## 5. A change request amends; it does not edit

Do not edit an agreed requirement because scope moved. File the change:

1. `open_requirement { req_type: "change_request", derive_from_thread_id: <target> }` with
   the proposed text. **The target is not modified while the CR is open.**
2. `apply_change_request { cr_thread_id, summary, title?, body_md?, acceptance_md? }`: the
   target is edited from the CR, gains the next version marked `cr_applied` with the CR
   recorded against it, and the CR closes. One act; it needs `acknowledge: true` because it
   writes a record the caller did not name.
3. To reject it instead: `transition_thread` the CR to `cancelled`, with `cancellation:
   "dropped"` and a `reason`.

If an application fails, nothing was saved and the CR is still open: apply it again.

## 6. Structure

- `parent_requirement_id`: the requirement it sits under (the tree).
- `derive_from_thread_id`: where it came from, either a promoted feedback or the requirement a CR
  amends.
- `module_id`: the part of the product it belongs to. Left out, an enhancement or a change
  request takes its parent requirement's module; otherwise the requirement is created
  unfiled and the answer carries `module_ask` (a question for the person: never choose for
  them) or `module_note` (the project has no modules: say so once). See `records.md` of the `keep` skill.
- `target_cycle_id`: the release it is aimed at.
- `link_threads { relation: "blocked_by" }`: a dependency. An open blocker warns on
  `in_progress`; it does not refuse.

## 7. A bug is against a delivered requirement

"Delivered" is a status: `review` (delivered, awaiting verification) or `done` (verified). A bug
reports that something that was released is incorrect, so it needs one of those on the other end.

```
open_task { task_type: "bug", requirement_id: <a requirement in review or done>,
            steps_md, expected_md, actual_md }
```

- Against a requirement that is **not** delivered, the work is unfinished, not broken: open a
  plain task under it (`open_task { requirement_id }`): or a **change request** if the
  requirement itself is what is incorrect.
- Against **nothing at all**: a plain task. The exception is a project with requirements off:
  there a bug needs no `requirement_id`, and keeps its report.
- Retyping an existing task to `bug` needs the link to be there already
  (`link_threads { relation: "derives_from" }` to the requirement), and removing a bug's last
  such link is refused until the task is retyped. With requirements off, neither applies.

## 8. Decomposing a requirement into tasks

A requirement is delivered by its tasks. Divide it once its statement and acceptance criteria
are agreed:

1. **One task per deliverable unit**: a piece of work that one person completes and that can be
   reviewed on its own. Each is `open_task` with `requirement_id`; the task takes the
   requirement's module unless the person names another.
2. **Place each task in the plan** with `parent_cycle_id` and `position` (or later with
   `manage_cycle_tasks`, in the skill that the `keep` skill names for cycles), and record the due date the person gives.
3. **Record the order of dependency**: a task that cannot start before another is linked with
   `link_threads { relation: "blocked_by" }`.
4. **Record the design choices** with `record_decision`, and link each specification or design
   artifact to the requirement with `link_threads`.
5. The division is a proposal. Present the list of tasks, with their titles in the person's
   words, before opening them.

## 9. Tracing delivery

`get_thread` on a requirement returns its delivery:

- `tasks`: the tasks that deliver it, each with its status;
- `acceptance_criteria`: each criterion with its `key` and its state;
- `open_bugs`: the bugs open against it;
- `change_requests`: the change requests against it;
- `children`: the requirements filed under it.

Report delivery from these fields: which tasks are done, which remain, and which criteria are
met. A requirement is not complete while a task that delivers it, a child requirement or a change
request against it is open (`children_settled_before_done`).

## 10. Verifying acceptance

1. Read the criteria from `acceptance_criteria`.
2. Mark each criterion on evidence with `update_requirement` and `acceptance_state`, by its
   `key`: the test that passed, the behavior observed, the record that delivered it. Never mark
   one on your own judgment alone.
3. A criterion that is not met becomes a bug against the requirement (§7), once the
   requirement is delivered.
4. Move the requirement to `done` once every criterion is met and every task that delivers it
   is settled. The control `acceptance_verified` requests every criterion marked as met (Ask at
   the Standard level); at Required, Done is refused until each one is.

## Do not

- Do not overwrite a requirement's text to reflect a new agreement: amend it, or file a CR.
- Do not choose a type and then look for a relationship to justify it: the relationship decides.
- Do not put acceptance criteria inside the statement, and do not write several criteria as
  one paragraph.
- Do not amend for a typo, and do not `update_requirement` for a real change of meaning.
- Do not flip `customer_visible` casually: changing exposure needs the project-manager
  capability, and the refusal says so. A new requirement's exposure is seeded from the
  project's own policy; omit the field and accept it.
