# Choose the right kind

Keep has **twelve kinds** and each has its own workflow: `task`, `requirement`, `module`,
`cycle`, `decision`, `note`, `risk`, `question`, `update`, `feedback`, `artifact`, `meeting`.
Choosing the kind is the first decision, and it is not reversible by editing.
Choose it deliberately.

## The three kinds most often confused

| Thing | Kind | Verb |
|---|---|---|
| A unit of work someone will do | task | `open_task` |
| What the work is **for** | requirement | `open_requirement` |
| The part of the product both belong to | module | `open_module` |

- **Anything genuinely new starts as a requirement.** Open the requirement first, then hang
  the work off it: `open_task { requirement_id }`. That link is what the requirement's
  Delivery pane counts.
- **Type follows relationship**, and the server enforces it:
  - a **bug** is against a requirement that is already **delivered** (status `review` or `done`):
    `open_task { task_type: "bug", requirement_id }`, with `steps_md` / `expected_md` / `actual_md`.
    Against a requirement that is *not* delivered the work is unfinished: open a plain task
    under it. Against nothing at all: a plain task.
  - a **chore or follow-up may stand alone** as a task with no requirement.
- A **module is a shelf, not work**: a name, a short description, an owner, and no dates,
  no timeline, no schedule. Requirements and tasks are filed into it with `module_id` or
  `link_threads { relation: "part_of" }`. A record belongs to **at most one module**, and a
  module is never part of anything.
- Anything with a start and an end is a **cycle** (`open_cycle`), not a module.

## Requirement, module and task intake

1. **Requirement.** Read the task the person named and its formal requirement link, if any. Find existing
   requirements and tasks in the project before proposing a new record. Reuse matches. When requirements are
   enabled and the work calls for one, propose the matching requirement or propose a new one with the statement
   and acceptance criteria. Follow the effective `requirement_first` control. A chore or follow-up may stand alone
   when the controls allow it. When requirements apply, a bug’s formal requirement must be in Review or Done. A Related link does not meet
   a formal requirement control. At the requirement step, group any missing acceptance criteria and module
   choice in one request when both apply.
2. **Module.** Propose the applicable existing module for the requirement and task, using the person's choice or
   the module the task will inherit. Follow the effective `module_on_records` control and the project's feature
   settings. If cycles and modules are disabled, omit this choice. If no module fits, ask only when a choice is
   needed. Honor an explicit choice to leave a record unfiled where allowed. Create a module only with the
   person's authorization and the name they give. Pass the confirmed existing module as `module_id` when
   opening the requirement. If the existing requirement is unfiled and the person selects an existing or newly created module,
   file the requirement with `link_threads` and `relation: "part_of"`, then read it back before opening
   the task. Verify the requirement's module before relying on inheritance.
3. **Task.** Obtain the answer to each required choice before opening the task. A clear instruction
   or standing authorization that covers the specific choice is an answer. Carry prior answers forward. At
   the task step, group any remaining requirement, module, release and release-estimate questions that apply.
   Apply Off, Ask and Required as returned by Keep. For Off, skip the prompt unless the person directly
   requests that choice. For Ask, ask once. If the person declines or gives no answer, leave the field unset
   and proceed only when the write is separately authorized and Keep permits it. Silence grants no
   authorization. For Required, ask once and wait on the action that needs the missing answer. An intentionally unlinked record remains
   unlinked unless the person authorizes a change or Keep requires a link and the person chooses it. Do not mark
   work Blocked merely because a filing choice is unresolved. Open only missing records using the normal tools
   in this order. Pass `requirement_id` on task creation when a formal requirement applies and read the
   task back to verify that link and its inherited or explicit module. Repair a missing or incorrect link
   only as authorized. Report any proposed replacement before changing an existing link. If Keep returns a
   question with a created record, follow up on that record rather than creating another. If Keep refuses without a write, resolve the refusal before retrying.

Before changing code or delivering the work, start the work session on the task. Check the session and any task
transition separately in the `start_work` response. A session may open while a task stays in its prior state.
At a move into active work, ask for a missing due date when the control calls for it, and record the date the
person gives. Follow the same control when opening a task into a cycle or directly in In progress.

## How Keep files a task or requirement

Before opening a task, follow the principal skill's requirement and module preflight. The following describes
the module outcome of a successful creation. A refusal means the operation did not create the record.

| You sent | What happens | What the answer adds |
|---|---|---|
| `module_id` | Filed there. | `module` (`source: "explicit"`) |
| nothing, and a parent is in a module | Filed with the parent: a task takes its requirement's module, else its parent task's; an enhancement or change request takes its requirement's. | `module` (`source` says which parent) |
| nothing, nothing to inherit, the project has modules | Created unfiled. | **`module_ask`** |
| nothing, and the project has no modules | Created unfiled. | **`module_note`** |
| `module_id: "none"` | A deliberate "no module". Nothing is asked. | nothing |

- **`module_ask` is a question for the person. Put it to them; never choose a module
  yourself.** It is a ready `request_form` call: send its `arguments` to `request_form`, or
  put the question in your reply where the client cannot draw a form. Then file the answer
  with `link_threads { src_thread_id, dst_thread_id: <the module's id from
  module_ask.modules>, relation: "part_of" }`. "None of these" means leave it unfiled and do
  not ask again.
- **Pass `module_note` on once.** It says the project has no modules yet. Tell the person
  once in the session and offer to propose a set for them to approve. Do not repeat it on
  the next record, and do not create modules they have not approved.
- Pass `module_id` whenever the person has said which part of the product this is, so there
  is nothing to ask.
- A record filed by inheritance was never chosen into that module, so filing it elsewhere
  with `link_threads` moves it in one step (`replaced_module`). A module that was chosen is
  protected (`already_in_module`): `unlink_threads` first.

## Modules

A module is created only with a name the person gave: `open_module { project_id, title }`.
Never create a set of modules to organize the project; when `module_note` says the
project has none, offer to propose a set for the person to approve.

- **The workflow is `active` → `retired`**, and a retired module may be made `active` again,
  with `transition_thread`. A module is not retired while a requirement or a task filed in it is
  open: the refusal lists each one. Settle them, or file them in another module, first.
- **The control `module_on_records`** makes Keep request the module of a new requirement or task
  (Ask at the Standard level, Required at Strict). The request is `module_ask`, above.
- **Find the unfiled records** with `list_threads` and `module: "none"`, per kind (`task`,
  `requirement`). Offer to file them; file only on the person's answer.
- Modules require `cycles_enabled`: without it, `open_module` is refused with
  `modules_disabled`.

## The journal kinds

- **decision**: `record_decision`. A deliberate choice plus the rationale, the alternatives,
  and the prior decision it supersedes. Use it for architecture, scope, tooling, process.
  It is **approval-gated by role**: for a project manager, the project owner or a workspace
  administrator it is recorded immediately (`status: "recorded"`); for a member it is a draft
  (`status: "awaiting_approval"`) until a project manager approves it. Where a workspace
  owner or administrator has enabled "Reject records not decided in time" in the workspace
  settings, every record awaiting approval that is not decided within the days to decide (30
  by default) is rejected, with the reason recorded; the setting is disabled by default.
  When the person asks for a
  decision to be drafted or proposed rather than made, send `status: "proposed"`: that is a
  proposal, not a draft awaiting approval. The decision is recorded as a proposal, for any
  person who may write to the project, and waits in the Queue for a project manager to
  decide it. Only a project manager, the project owner or a workspace administrator moves a
  decision to `decided`, `revisited` or `superseded`, or modifies one once it is decided; a
  member is refused with `manager_required`. Say so; do not retry.
- **note**: `record_note`. A date-anchored moment with **nobody in it**: a journal entry, an
  email log, a captured Slack thread, an observation. Notes are **immutable** once recorded.
  `record_note` no longer accepts `note_kind: "standup"` or `"meeting"` for a **new** note:
  that call is refused with the slug `note_kind_retired`, naming `record_meeting` as the
  tool to use instead. Notes recorded before this change keep their old `note_kind` and are
  unchanged and still editable.
- **meeting**: `record_meeting`. Something that happens at a time, with people in it: a
  standup, a sprint review, a demo, a customer call, a workshop. Inputs: `title`; a
  free-text `meeting_type` in the project's own words ("Standup", "Sprint review", "Customer
  call": there is no fixed list); `scheduled_at`, an ISO timestamp **with a time** (a dated
  entry with no time is a note, not a meeting); `duration_minutes`; `attendees`, workspace
  members by `user_id` (or the literal `"me"`), or outside guests as `{ name, org }`, only
  members carry time; `body`, the agenda before the meeting and the minutes after, one field
  edited in place; `outcomes`, thread ids of records that already exist and came out of the
  meeting; and `repeat_of` to hold it again. **Status follows the date**: a `scheduled_at` in
  the past records the meeting `held`, one in the future records it `scheduled`: a meeting
  cannot be held in the future.
- **artifact / document**: `create_artifact` (or `record_knowledge`). Durable reference
  material meant to be re-read and kept current: a spec, a runbook, an RFC, release notes.
- **risk**: `record_risk`. Something that could cause harm if unaddressed, with severity,
  likelihood and a mitigation.
- **question**: `open_question`. Something that needs an answer before work proceeds.
- **update**: `publish_update`. A status report for stakeholders. Approval-gated by role in
  the same way: published immediately for a manager, held as a draft for a member. `stage: true` places a
  manager's update in the Queue as a draft instead. `share_artifact` takes the same `stage`. Moving an
  update awaiting approval to `published` is a project manager's too.

**Decision or note?** If a choice was made and the team will need to know why later, it is a
decision. If it is a record of what happened at a moment in time, it is a note. Do not
record a decision to capture a meeting, and do not bury a choice in a meeting note.

**Meeting or note?** People met at a time → `record_meeting`. Something you wrote alone →
`record_note`.

## Feedback, and when it becomes a requirement

- **feedback**: `record_feedback`. Inbound customer or user signal: a bug report, an idea, a
  question about the product, general commentary relayed from a conversation, an email, a
  call. It lands in the project's Feedback inbox at status `new` for triage. It starts
  Internal: pass `customer_visible: true` when relaying a customer's own words they should
  see. Feedback from the site widget starts customer-visible.
- **A reporter who logged in through the widget** reads their own reports there, and the
  only words of yours they read are a reply you mark: `reply_to_thread { thread_id, body,
  for_reporter: true }`. It reaches them as plain text signed "Project team", so write it
  for them and leave out names and links. A marked reply is never Internal. The call is
  refused on anything but feedback with a logged-in reporter, and on a
  report the team marked Internal. Read `reporter_can_read` on the record's `detail` first.
  `reporter_verified` says the address was proven. They cannot answer in the widget.
- **A comment is Internal unless you say otherwise.** The team reads it and no customer
  does, on any record. `reply_to_thread { thread_id, body, audience: 'customer' }` shows it to
  the customers who can read the record, and is refused on a record that is not shared with
  one (`customer_shared` on `get_thread` says which). Only send a customer what is meant for
  them. A customer comments only on an open question that is shared with them, and that comment is
  always customer audience; any other comment by a customer is refused.
- Feedback is **not** the team's own work item. For that, use `open_task`. For an internal
  open question, use `open_question`.
- When a piece of feedback points at something genuinely new the product should do,
  **promote it**: `open_requirement { derive_from_thread_id: <feedback thread id> }`. That
  is the promotion path: do not open a task straight from feedback and lose the provenance.

## Change requests

A change request is **its own requirement record**, not an edit:

1. `open_requirement { req_type: "change_request", derive_from_thread_id: <target
   requirement id> }`. While it is open, the target is **not modified**.
2. `apply_change_request { cr_thread_id, ... }` applies it: the target is edited from the
   CR's proposed text, gains the next version marked `cr_applied`, and the CR moves to
   `done`. One act. It needs `acknowledge: true` because it writes a record you did not name.
3. Rejecting a CR is an ordinary `transition_thread` to `cancelled`, with `cancellation:
   "dropped"` and a `reason`, not an application.

## Links, not copies

A record points at what it relates to; it never copies it. Use `link_threads` with:
`parent`, `related`, `blocks` / `blocked_by`, `derives_from`, `supersedes`, `references`,
`part_of`.

## Artifacts: one per document, kept current

An artifact is the current copy of one document, and its versions are its history. Keep saves
each new body as a new version, so a rewrite loses nothing.

1. **Search before you create.** Call `list_artifacts` (with `q`, and `include_archived` when
   the document may have been archived) or `search_threads`. If an artifact for the same
   document exists, change that artifact; do not create another.
2. **One artifact per document.** Never create a copy, a dated duplicate or a second version
   as its own artifact. A revision of the same document is a new version of its artifact.
3. **Update it to make a version.** Replace the body with `update_artifact`, or change part of
   it with `edit_artifact`. Every earlier version remains: `list_artifact_versions` lists them,
   `read_artifact` with `version` reads one, and `restore_artifact_version` makes one current
   again. A rewrite in place is therefore safe.
4. **Save the final copy only.** Working text remains where the work is done until it is final; the
   artifact receives the final text.
5. **Retain only what is needed.** When an artifact is superseded or no longer used, propose to
   archive it, and call `archive_artifact` on the person's word; `unarchive_artifact` restores
   it. Any removal beyond archiving is the person's decision: `delete_thread` moves a record to
   the recycle bin, and no tool deletes an artifact permanently. Release notes attached to a
   closed release remain as they are.
6. **File and link related artifacts.** Put related artifacts in one folder (`create_artifact` with
   `type: "collection"`, then `collection_id`, or `move_artifact`), and link each artifact to
   the record it serves with `link_threads`.

## Before you open anything

- **Never invent a title.** Every tool that opens a record requires the title to come from what the user
  actually said. If they said "add a task" or "add a module" without saying what it is, call
  `request_form` to collect it, then open it next turn from the submitted values. If
  `request_form` answers `ask_in_chat`, which is what most clients get, because they cannot
  draw a form, ask those questions in your own message, wait for the person to answer, and
  then call the tool `next` names with their values.
- **The write tools ask for themselves.** `open_task`, `open_requirement`, `open_module`,
  `create_project` and `record_meeting` ask the person for a required detail you left out,
  before they write anything. If nobody can be asked, the call is refused
  (`validation_failed`) and the refusal carries `details.ask`: the questions, and the
  instruction to put them to the person and call again. A refusal like that wrote nothing:
  so read it as a question to relay, never as an error to retry.
- Do not invent a set of modules for a project because it looks tidy.
- Resolve people with `list_members` before passing any `assignee_id` or `owner_id`: a
  user id that was not returned by that call is rejected server-side.
- To find what already exists: `list_threads` for type-bounded enumeration in a project,
  `search_threads` when a term or concept is named, `list_recent_activity` for time windows,
  `workspace_briefing` for "how does the week look".

## Do not delete to fix a mistake

Members never delete; they move status: cancel a task or a requirement, stating with
`cancellation` whether the work was `dropped` or `replaced` (with `replaced_by`), or move a
question to `abandoned`. Deletion is manager-only, goes to a recycle bin for 30 days, and needs
`acknowledge: true`. The principal skill lists the calls that carry a gate.

## Change a text on the version you read

Two people, or a person and an assistant, may change the same text. Keep refuses a save that
would replace a change you never saw, when you tell it which version you read.

1. Read the record with `get_thread` and keep its `updated_at`.
2. Send that value as `expected_updated_at` on the call that changes the text:

| What you change | Call | Field the refusal names |
|---|---|---|
| A record's title or description | `update_thread` | `title`, `body` |
| A bug's steps, expected result or actual result | `update_thread_detail` | `steps_md`, `expected_md`, `actual_md` |
| The answer to a question | `update_thread_detail` | `answer_md` |
| The goal of a cycle | `update_thread_detail` | `goal_md` |
| A requirement's title, statement or acceptance criteria | `amend_requirement` | `title`, `body`, `acceptance` |
| The requirement a change request amends | `apply_change_request` (the requirement's `updated_at`, not the change request's) | `title`, `body`, `acceptance` |
| An artifact's title | `update_artifact` | `title` |

3. After a save, use the `updated_at` the call returns as the base of your next save to the
   same record. Do not send the value you read before your own save.

The refusal is a `conflict` whose `details.reason` is `edit_conflict`. It names the `field`,
who changed it (`changed_by_name`) and when (`changed_at`), and nothing was saved. Read the
record again, compare the current text with yours, and save on the current version. When the
two texts disagree on meaning, show the person both texts and ask which text is to be retained. Never send your
text again unchanged to overwrite theirs.

A save is refused only when the same field was changed after the version you read. A reply, a
label or a work session on the record does not refuse it. Without `expected_updated_at` the
last save stands, as before.

## Record-writing details

**`due_date_on_active_task` (`ask`, `required`).** An active task carries a due date: when it has none, propose one when you start the task, move it to In progress, or open it into a cycle or directly in In progress, and record the date the person gives, never your own.

**Never invent a title or a detail.** Use the person's words. If something required is missing, ask with
  `request_form`. A refusal that carries `details.ask` wrote nothing. Put the question to the person before calling again.
**Use verified identifiers.** Resolve people with `list_members`. Find existing records with `list_threads` or `search_threads` before opening a new one. Search for an artifact before you create one; update the existing artifact to make a new version, and never save a copy.
**Change a text on the version you read:** send `get_thread`'s `updated_at` as `expected_updated_at` on `update_thread`, `update_thread_detail`, `update_requirement`, `amend_requirement`, `apply_change_request` and `update_artifact`. A refusal with `details.reason` `edit_conflict` means that nothing was saved. Read the record again and save on the current text.
**Dates are ISO** (`YYYY-MM-DD`, or an ISO timestamp), and "today" is the person's: use
  `calendar.today` from `workspace_briefing` (with `time_zone` and `week_starts_on`), never your own clock.

Put the record's code in the commit message, in square brackets at the end: `fix(export): round the totals [ABC-12]`. `start_work` returns the code.

If no record is open when you are about to commit, ask which record the work belongs to.
Keep cannot prevent a commit that cites no record; ask on every occasion. A commit already made without the code is
recorded with `checkpoint_work` and its `commits`, and you tell the person it does not cite the record; never rewrite
pushed history. With the GitHub app, `get_commit_changes` returns a record's commits as a diff and `read_repo_file` a file.
