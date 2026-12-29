# Time: a work session while you work, or a log after the fact

Time in Keep is a **log of effort**, not a clock and not an invoice. Keep records two kinds
of time, separately:

- **Assistant time** is the assistant's work. Keep calculates it; it is never asked of the
  person, and nobody edits it.
- **User time** is the person's own time, and nobody else's. Keep suggests it, and the
  person confirms or modifies it.

Assistant time and token counts are provisional estimates, calculated from the recorded compute and the data available.

User time is written down in two ways:

1. **A work session**: `start_work` when you start work on a record, `checkpoint_work` as you go,
   `pause_work` or `stop_work` when you leave it. The session's entry is the suggestion.
2. **`log_time`**, for the person's own work that no session covered, in minutes the
   person gives.

Both write the same kind of entry: the calling person's minutes, on a record, with a note.

User time needs the project's Person time tracking to be Simple or Advanced
(Configuration › Delivery standards › Time tracking), which `get_project` returns as
`ways_of_working.person_time_tracking`:

- **Simple** (Project level): a person records time on the project without naming a record:
  pass `project_id` alone to `log_time`. Time recorded on a task is still accepted. Done does
  not require time on the task, and the time controls do not apply.
- **Advanced** (Task level): time is recorded on a record. `log_time` with `project_id` alone
  is refused with `time_needs_record`. The time controls apply: Time at Done, Time is settled
  before Done, Time when a task moves to Review and Estimates on tasks.
- **Off**: no user time is recorded or suggested, and `log_time` is refused with
  `time_tracking_disabled`. Ask the person; do not modify the setting to clear the error. A work session
  still opens and keeps its work log, and the answer states that no time was recorded.

Assistant time has its own setting, Assistant time tracking, On or Off
(`ways_of_working.assistant_time_tracking`). The two settings are independent, and a project
manager modifies either at any time, from the moment it is saved.

## A work session

```
start_work { thread_id, also_thread_ids?, client_session?, client_label? }
checkpoint_work { session_id, note, commits?, usage? }
pause_work { session_id, summary, next?, commits?, usage?, preview?, confirmed?, minutes?, allocation?, as_of?, preview_ref? }
stop_work { session_id, summary, next?, commits?, usage?, preview?, confirmed?, minutes?, allocation?, as_of?, preview_ref? }
get_work_session { thread_id? }
```

- **`start_work`** opens a session on the record. A **task** moves to `in_progress` and is
  assigned to the person if nobody holds it. No other kind changes status when work on it
  starts. A task somebody else holds is not taken: the call is refused with `held_by_other`
  and says who holds it. Say so and ask.
- **`also_thread_ids`** names further records when one change serves them all (a fix that
  closes two bugs, a change that meets two requirements), up to ten. They open together
  with `thread_id`, each checked as `thread_id` is, and share the time equally. Name them
  only when the work really serves each one; otherwise start work on one record at a time.
- **`client_label`** is how your client is named on the record (for example "Codex", or "Grok Build", formerly Cursor), up to
  40 characters. Optional. `client_session` is the conversation's identifier: the one
  `connection_status` returns, or the one the Keep plugin gives you
  (`connection.md` of the `keep` skill). Send it on this call and on every other Keep call. With
  it, starting a second record closes the first, and the assistant time is recorded on the
  record in focus. Without it, `start_work` returns one: send that one from then on.
- **`checkpoint_work`** is quiet: it adds a line to the record's activity and grows the
  time entry, creating it on the first checkpoint.
- **`commits`**, on `checkpoint_work`, `pause_work` and `stop_work`, is a list of
  `{ sha, message, repo }`. `repo` is the `owner/name` of the checkout's git remote (from
  `git remote get-url origin`). Each commit goes on the record's Development tab, and Keep
  checks it with GitHub when the workspace has the GitHub app and the repository is
  connected to the project: a checked commit is marked, and a sha GitHub does not know is
  not linked. Without `repo` a commit is linked only when the project has exactly one
  connected repository; the answer says when one was not linked. The commits are also
  listed in the summary comment, as before.
- **`pause_work`** and **`stop_work`** work the same way and mean different things: pause
  means "coming back", stop means "done for now". Each closes the session and posts **one**
  summary comment. To resume, call `start_work` again.
- **`get_work_session`** lists what you have open. Use it when a conversation starts or
  resumes, and whenever you no longer have a `session_id`.

### Usage: what your client reports

`checkpoint_work`, `pause_work` and `stop_work` take an optional `usage`:

```
usage { model, input_tokens, output_tokens, cache_tokens }
```

- Pass it **when your client exposes these figures**, for the work since your last
  report: the model and the token counts. Send only the fields you have; every field is
  optional. Keep does not ask for the time the person was active.
- **When the Keep plugin sends the token counts of your session**, you are told so at the
  first prompt. Then do not send `usage`: the figures would be counted twice.
- **Never invent figures.** Do not estimate tokens from the length of the conversation. A
  client that reports nothing is recorded as "Tokens not reported", which is correct.
- Tokens are recorded as indicative, for reference only. They are kept separately from
  time, are never added to it and are never priced.

### Assistant time and user time

**Assistant time** is the time your session spent working, recorded against the record in
focus. Keep calculates it in one of two ways, and the record states which:

- **Measured by the Keep plugin**: in a client where the Keep plugin reports the session's
  activity (Claude Code, including its Code tab in the Claude desktop application; Codex, once
  the person has trusted the plugin's reporting; Grok Build, with the Keep plugin installed, once you
  have made the connection_status call its instruction asks for), each
  turn from the person's prompt to the end of your reply is counted in full, up to a limit per turn,
  and each subagent's work is counted as its own run on the same record. Once the session
  is associated with its project, Keep records its time for that project from the first
  turn, whether or not a record is in focus. Work before a record is in focus is attributed
  to the record the work then focuses on; otherwise it remains on the project, unallocated.
- **Measured from Keep's calls**: elsewhere, Keep sees only its own calls. Every call that
  names the record counts as activity, and an inactivity period equal to the project's Idle
  limit (10 minutes by default) closes the work session. Assistant time is counted for an
  interval of up to five minutes between two calls, or up to the Idle limit if that is
  shorter, and none is counted for a longer interval unless the Keep plugin reports the
  work. Call
  `checkpoint_work` after each completed step, and at intervals of no more than five minutes
  within a long step. The calls of one conversation form one run when each carries the
  conversation's `client_session`. A conversation that only reads, with no work session and
  no change to a record, records no assistant time and leaves nothing to settle, provided that
  no work session of the person is open while it reads.

**User time** is suggested from the person's own acts during the session: prompts, answers
to your questions, approvals, answered forms, reviews and meetings. The Keep plugin reports
when the person prompts and, in Claude Code, answers your question, never what they
wrote. In a session associated with its
project, the person's acts that reached no record are suggested as one entry on the
project. A session in which the person did not act suggests no user time; only the assistant
time is recorded. User time is only suggested: it awaits the person's decision in My time ›
To settle, and is never confirmed on their behalf.

While a session the person started works or waits for them, the minutes within the
presence window after their last act are also suggested, as presence while assistants work;
a long reply extends the window by a reading allowance. Keep counts a minute once across
sessions, meetings and manual entries. A turn that Claude Code starts itself, such as a
scheduled task, is reported as a prompt, because Claude Code does not state who started it:
Keep cannot exclude it, and the person modifies the suggestion when they confirm their time.

**A manual entry takes precedence.** For each minute, Keep counts one source, in this order:
a range the person already confirmed, then a manual entry the person recorded with a start and
end time (`started_at` with `ended_at`), then their own act, then presence while assistants work.
Such a manual entry over confirmed presence is counted, and the confirmed presence it covers
is reopened for the person to confirm again while its week is open; in a locked week the
confirmed figure stands. A manual entry given as a duration only (`minutes`, with or without a
`day`) is counted on its day as manual time and has no start or end time.

**Every minute of user time carries its source**, and Keep shows the sources separately in My time,
Team and the reports: **Own acts** (the person's prompts, answers and approvals), **Presence while
assistants work** and **Manual** (time the person entered). Time recorded before the sources were
identified is shown as "Source not recorded". When several sessions run at the same time, Keep allocates each
minute to one session: the one the person acted in most recently, or the one waiting for them. That is an
allocation, not a measurement, and you state it as one. Assistant time is a separate measure and is never
added into user time: when you report both, give each figure with its name, and when you give a total, state
which of user time, assistant time or combined time it is. Until the person confirms a suggestion, it can
change as overlapping work completes; a confirmed entry is never moved.

**A week locks.** Each week stays open for two days after it ends, unless a workspace setting changes
that. A write of time to a locked week (`log_time`, `update_time_entry`, a confirmation in `stop_work`) is
refused with `week_locked`. Do not retry it and do not attempt another method: tell the person what the
refusal states. Only a workspace administrator records a correction to a locked week:
`update_time_entry` with `minutes` and `correction_reason`, on their word. The correction is kept
beside the original entry.

The assistant never asks the person for either figure. The summary states both, and the
person confirms or modifies the user time only.

A checkpoint on a work session closed after inactivity resumes the work as a new work
session: the answer returns the `session_id` of the new work session, and `resumed_from` names
the closed work session. Time is recorded again from that checkpoint, and the interval in
between is not counted. Only a checkpoint from the same conversation (the closed work
session's `client_session`) resumes the work; a subagent's checkpoint does not, and its answer
carries `resume`. A stop, or a checkpoint that cannot resume the work, is still accepted and updates the
same entry, so a late summary is not lost.

### The person's prompts, where the Keep plugin does not report them

The Keep plugin's statement is the instruction the plugin gives at the first prompt: it begins
"Keep is connected as" and gives you the session's identifier ("send client_session with the
value …"). The answer to your own `connection_status` call is not that statement. Where the
statement is not in your context (the plugin did not run in this conversation, or the assistant
in use has no Keep plugin), report each prompt of the person yourself, while Keep is in use in
the conversation:

```
record_agent_activity { event: "person_prompt", session_id }
```

- **`session_id`** is the conversation's `client_session`, the one Keep issued (it begins with
  `kcs_`). Make the call only with such an identifier. The call names the workspace of the
  work, as your other Keep calls do.
- Report each direct message from the person once, upon receipt. If Keep has not issued
  the conversation identifier, obtain it first and report the message immediately afterward.
  Report a message received during an active turn even if the turn began without a message
  from the person. Only the assistant receiving the direct message makes this call. Subagents
  do not make it.
- **Person time tracking must be confirmed On** for the conversation's project when Keep receives
  the report and again when Keep records it. If the setting is Off or Keep cannot confirm it at
  receipt, the report is ineligible. Opening a work session later does not make that report eligible.
- **Send only the fields above.** The assistant sends no prompt text, summary or length.
  Keep records eligible reports as the person's own acts, separately from the Keep plugin's reports.
- **Keep records these reports only from the person's acceptance of the Terms of Service dated
  25 November 2026 or of a later version.** For a person who has not accepted them, Keep answers the report and
  records nothing. Make the call in every case; do not ask the person about it.
- After `recorded: false`, report each later direct message once when it arrives. Do not
  resend the earlier message.
- **Where the Keep plugin's statement is in your context, make no such call:** the plugin
  reports the person's prompts itself.
- In Code Mode, make the call directly: never in a `code` script and never through `use_tool`.
- After the person declines Keep for the conversation, or asks you not to track the work, make
  no such call.

### The person's answers to question cards, and the words of your answer, where the Keep plugin does not report them

These two reports follow the same condition as the report of a prompt above: the Keep plugin's
statement is not in your context, Keep is in use in the conversation, and you send only
the conversation's `client_session` as `session_id`. The call names the workspace of the work.

**An answer to a question card.** When you put a question to the person in a card (a question with options, a form or a request for approval that you present in the assistant's interface)
and the person answers it, report each answer once, upon receipt:

```
record_agent_activity { event: "person_answer", session_id }
```

- Report the person's own answer to your card only. Send no part of the question, of the options or
  of the answer, and no other field.
- An answer is the person's own act, as a prompt is. It is recorded only when the project's Person
  time tracking is confirmed On, as for a prompt.
- Only the assistant that receives the answer makes this call. Subagents do not make it.
- Do not report an answer to a form that Keep presents through the connector: Keep does not record it as the
  person's act.

**The words of your answer.** When you finish an answer to the person and your turn ends, report the
number of its words with your turn report:

```
record_agent_activity { event: "turn_end", session_id, output_words }
```

- **`output_words`** is the number of words in the text that you addressed to the person in that
  answer, counted as runs of characters separated by spaces. Do not count code that you ran, the output of tools or
  your reasoning. Send the figure that you count. Do not estimate it from the length of the work.
- Send no model, token count or other field with it. Keep records the figure as reported by the
  assistant and not verified, and uses it only to estimate the time that the person takes to read your
  answer, at the workspace's reading speed and within its maximum extension.
- Send it once for each answer. Send it only if you made a call to Keep during the turn that it
  ends; a report that Keep cannot match to such a turn is not recorded.

**Both reports are accepted only where the person and an owner of the workspace have accepted the
Terms of Service that name them.** Before then Keep answers the call and records nothing. Make the
call in every case; do not ask the person about it, and do not repeat an earlier report after
`recorded: false`. Where the Keep plugin's statement is in your context, make neither call: the plugin
reports both itself. In Code Mode, make the call directly: never in a `code` script and never through
`use_tool`. After the person declines Keep for the conversation, or asks you not to track the work, make
neither call.

### Subagents, and conversations you start

A subagent shares this conversation's Keep session, and a separate assistant session is a conversation
of its own. The `keep` skill states the rule, in its
`connection.md`.

### Switching records

Switch when the subject of the work really changes for more than a few minutes: checkpoint,
then `start_work` on the other record. A glance at another record to reread something is
not a switch. When one change serves several records, name them together with
`also_thread_ids`.

### Time as the work proceeds

Keep records time while the work is done, never only when a task closes:

- **A work session for every piece of Keep work.** Call `start_work` before the first change,
  without waiting for the person to ask. Under the conversation's issued `client_session`, once
  the person and an owner of the workspace have accepted the Terms of Service of 29 November 2026 or a later
  version, `start_work` also associates the conversation with the record's project. Keep can record
  eligible reports on that project even while no work session is open. Eligibility still requires
  Person time tracking to be confirmed On at receipt and at recording.
- **Each completed step: `checkpoint_work`.** Its answer carries `time`: `assistant_minutes`, the
  work session's assistant time so far (calculated), and `user_awaiting_confirmation`, the
  person's own user time on the record that awaits their confirmation (`minutes`, `entries`). A work
  session closes after the project's Idle limit without a call that names its record. While
  the Keep plugin reports the assistant's work, the work session is not closed during a
  reported turn (for up to four hours) or within 30 minutes of the run's last activity. A checkpoint on a work session closed after
  inactivity resumes the work and returns the `session_id` of the new work session: use it in
  later calls. Where the answer carries `resume` instead, call `start_work` again on the same
  record, so that the time from then on is recorded.
- **After each completed piece of work: the confirmation request.** The `confirmation` in the
  `checkpoint_work` answer states whether to ask now (`ask: true`), with the words in `text`.
  It does not depend on `stop_work` or `pause_work`. Put `text` to the person exactly as written,
  and record their answer:
  - **They confirm** → `update_time_entry { entry_id }` for each of `entry_ids`.
  - **A modified figure** → `update_time_entry { entry_id, minutes }`.
  - **"After the next piece"** → send `confirmation_choice: "after_next_piece"` on the next
    `checkpoint_work` only. That answer requests nothing. The request after it includes the time
    still awaiting confirmation.
  - **"This conversation only"** → send `confirmation_choice: "this_conversation_only"` on every
    later `checkpoint_work` of this conversation. Keep requests nothing for it, and stores the
    choice nowhere: another conversation asks again.
  - **No response received** → the time stays awaiting confirmation, and the request is put
    to the person again after the next completed piece of work.
  Never confirm time on the person's behalf, and never send `confirmed` or `minutes` without
  their answer. When `ask` is `false`, say nothing about confirmation.
- **Each completed piece of work: the summary.** When a step the person asked for is delivered,
  at a natural break, and before a long wait, close the work session with `stop_work` (or
  `pause_work`, if the work will continue) and `preview: true`, show the summary, and record the
  person's answer (next section). Then call `start_work` again if the work continues. The person
  confirms, modifies or declines each piece of work when it is completed. Each piece of work that
  the person confirms becomes its own entry, so a task worked across several sessions carries
  several entries; time on the same record and day that still awaits confirmation is held as one
  suggestion.
- **An unanswered suggestion is retained.** A suggestion the person has not answered is saved
  awaiting confirmation, and it appears immediately in the person's My time.

## The summary, and the person's yes

Time is saved as it accrues and stays **awaiting confirmation** until the person confirms it.
Time awaiting confirmation is real: it counts in your own totals and for Done. The mark
only says the person has not looked yet. Confirming is theirs to do, never yours.

Show the summary at a stopping point: the work on the record is finished, or you are
parking it.

1. `stop_work { session_id, preview: true, summary, next? }` (or `pause_work`). It writes
   nothing. It returns `proposal`, `confirm` and `preview_as_of`, the instant of the preview.
   For grouped confirmation it also returns `preview_ref`.
2. Show the person `proposal.text` as it is. It reads like this, and ends with the question:

   ```
   **ABC-12** · 15:35–16:40 IST (UTC+5:30)
   - Added the per-person column to the export
   - Covered the empty-month case with a test
   - Commits: a41c9e2

   Assistant time (calculated; it cannot be edited)
     Claude Code  15:35–16:40  52m  Tokens not reported

   Your time, 15:35–16:40
     active 12m · engaged 41m · elapsed 1h 05m

   Suggested user time (41m in total):
     ABC-12  41m  15:35–16:40

   Confirm the suggestion, or state the modified figure.
   Time outside this session requires a separate entry.
   If no response is received, 41m is recorded as suggested and marked as awaiting confirmation.

   Suggested user time for this session: 41m on ABC-12, at most 1h 05m. Do you confirm it, or modify it?
   ```

   The assistant time is the assistant's own, calculated by Keep; it is shown, not asked about.
   The person answers for their own time only. Where the client reported its token usage, a
   run reads "N reported tokens (indicative)". The times are in the workspace's time zone
   and the line names the zone. Do not rewrite them into another zone. When the person did
   not act during the session, the summary states that no user time is suggested and asks
   only whether the summary is correct.
3. Record what they say:
   - **they confirm** → `stop_work { session_id, summary, confirmed: true, as_of, preview_ref? }`.
     Pass the preview's `preview_as_of` as `as_of`. When the preview returns `preview_ref`,
     pass it unchanged. If Keep refuses a missing or stale reference, request a new
     preview, show the new summary and ask the person to confirm it. A refusal records no confirmation.
   - **a modified figure** ("50 minutes") → make the same call with `minutes: 50`.
     Any figure up to the time since the start is theirs to give. More
     than that is refused (`confirmed_over_elapsed`): other work goes to `log_time`.
   - **no user time suggested** (the person did not act in the session) → `stop_work
     { session_id, summary, as_of }`, with neither `confirmed` nor `minutes`: the assistant
     time is recorded and nothing awaits confirmation.
   - **no response received** → `stop_work { session_id, summary, as_of }`
     with `as_of` from `preview_as_of`. Omit `confirmed`, `minutes`, `allocation` and
     `preview_ref`. The figure the preview stated after "If no response is received" is saved awaiting confirmation; the wait for
     an answer is not counted. It waits for them in Keep, under Time.
   - **they do not want it recorded** → do not send `confirmed`. Tell them that what was
     already saved is on the record, awaiting confirmation, and that they can change or
     delete it in Keep. No tool deletes a time entry.

`minutes` without `confirmed: true` is refused. `confirm` is the same question as a ready
`request_form` call, for a client that can draw a form.

### Concurrent records are asked together

When the session named several records, or another session of the person's ran at the same
time, the summary asks for all of those records together: it lists the assistant time, the
person's active, engaged and elapsed time, and the figure suggested for each record, and
states the limit ("ABC-16 and ABC-20 together cannot exceed 30m"). Show it as it is.

- **They confirm** → `stop_work { session_id, confirmed: true, as_of, preview_ref }`.
  Copy `as_of` from `preview_as_of` and pass `preview_ref` unchanged from the preview shown.
- **Different figures** → add `allocation: [{ thread_id, minutes }]` to the same call,
  with one row per record the person gave a figure for. Keep refuses an allocation above the
  elapsed time shown in the summary (`allocation_over_elapsed`). Ask the person to revise
  the allocation. For a stale preview, request a new preview, show the new summary and ask
  the person to confirm it.
- **No response received** → `stop_work { session_id, as_of }`. The suggestion is marked as
  awaiting confirmation. Omit `confirmed`, `minutes`, `allocation` and `preview_ref`.

### Time that awaits the person's decision

`list_time_entries` with `to_settle: true` returns the person's own time that awaits their
decision, for this week, a period (`from`, `to`), one project or one record: assistant runs not
yet allocated to a record (each with its `segment_id`), user time awaiting confirmation, and
periods in which concurrent work overlaps. Present it to the person and act only on their answer.

- **An unallocated run** is allocated with `allocate_time { segment_id, thread_id }`, to a record
  that the run modified or created, on the person's word. Only the person who directed the run
  allocates it, and only once: a second call is refused (`segment_already_allocated`). Their own
  unallocated user time over the same window moves with it, and the assistant time does not change.
  On the person's word, a run is instead retained as project time with
  `allocate_time { segment_id, retain: true }`, without `thread_id`; the same person retains it,
  once (`segment_already_retained`), and their user time does not move.
- **User time awaiting confirmation** is confirmed through `stop_work` at the close of a
  session, or with `update_time_entry` on the person's word.
- **An overlap** is settled by the person in My time › To settle. No connector tool settles it,
  except for a period too large to edit (next item).
- **A period too large to edit** record by record is confirmed, after the person agrees, with
  `update_time_entry { period }` in place of `entry_id`. `period` is the value that To settle or
  `list_time_entries` names for it, and the call confirms the split Keep calculated for the
  period, the elapsed time counted once. A large period may be confirmed in parts: when the
  answer states that only part of the split is confirmed, call `update_time_entry` again with
  `period` set to the group identifier (`ccgl_…`) that the answer names, until the answer states
  that the split is confirmed.

### The summary comment

`pause_work` and `stop_work` post exactly one comment on the record. Keep writes its first
line. You supply the rest:

- **`summary` says what the work session achieved**, past tense, in one line. The comment already
  lists the checkpoint notes: do not repeat them in it.
- **Commits by sha**, if any were made.
- **`next` only when something is left**: the person's words, or what is genuinely open on the
  record, such as an open checklist item. Never invent one to fill the space.

## `log_time`, for work no session covered

```
log_time { thread_id | project_id, minutes | (started_at + ended_at), day?, note, preview?, confirmed? }
```

- `thread_id` is the record the work was for, of **any kind**. Under Person time tracking
  Simple, `project_id` alone records the time on the project; under Advanced it is refused
  (`time_needs_record`): open a task if the work has none.
- Give `minutes` (1 to 1440), or `started_at` with `ended_at`.
- `day` is the calendar day the time is for, `YYYY-MM-DD`, in the person's own day. It
  defaults to their today.
- `note` says what was done.
- `confirmed: true` when the person gave or agreed to the figure. Without it the entry is
  saved awaiting confirmation, which is right for a figure you estimated.
- `preview: true` shows what would be recorded, with the `day` it would be filed on, and
  writes nothing.
- The entry always belongs to the calling person. You cannot log time for someone else.
- Backdating is bounded by the project's `time_backdate_days`. A day outside it is refused.

### Never invent a person's time

Assistant time is never asked of the person: Keep calculates it. Ask the person only for their
own work that no session covered, and `request_form` with one number field is the way.
When Keep wants that figure it hands you the form already written: `time_ask` on a task's
move to `review` with no time recorded, and `details.ask` on the `done` refusal. A task
with recorded assistant time needs neither, and nothing is asked. Send the form, then call
`log_time` with the answer. If the person cannot say, estimate from the work you actually
did and say so in the note ("estimated from the work done"). An estimate stated as such is
honest. A round number nobody can account for is worse than no number.

## Dates, and whose today

"Today" is the person's, not yours.

- `workspace_briefing` returns `calendar`: `today`, `weekday`, `time_zone`, `utc_offset`
  and `week_starts_on`.
- `list_time_entries` returns `today` and `time_zone` with every answer.
- **"Log it for today":** leave `day` out.
- **"Yesterday", "last Friday":** count back from `calendar.today` and send that as `day`.
- **"This week"** starts on `calendar.week_starts_on`. In a read, prefer the `when` preset
  over working out the bounds.
- When you tell the person the day on which the time was recorded, say the `day` Keep returned.

## A meeting's time goes on the meeting, and everyone records their own

There is no way to record a meeting's time for anyone but the caller. After you write a
meeting up (`record_meeting`), record only the person's own time:

- `transition_thread { thread_id, new_status: "held", duration_minutes, attended, book_my_time: true }`
  in the call that marks it held, or
- `log_time { thread_id: <the meeting> }` afterwards.

`attended` names who was present: user ids (or `"me"`) and guests by their exact name; omitted,
everybody on the meeting was present. `book_my_time` refuses the whole move when the person did
not attend. The other attendees are not left out: each of them is offered their own entry in
Keep. Outside guests carry no time.

## The Done gate

The gate applies only under Person time tracking Advanced, through the control
`time_at_done`. While it is Required (the default at the Standard and Strict levels; below the Professional
plan a Required control applies as Ask),
`transition_thread` to `done` is refused on a task with neither assistant time nor a time entry
on it (`done_requires_time`). At Ask, Keep requests the time and the move proceeds. Under Simple
or Off, Done does not require time on the task. Recorded assistant time satisfies the gate, and
so does a session's own entry, confirmed or not. `cancelled` is free. Other kinds have no such gate.

**The time in the closure snapshot.** Before a task moves to Done, `transition_thread` with
`preview: true` returns `snapshot.time`: the assistant time on the task (provisional, per run
when there are several), the person's user time (the confirmed figure, or the suggested
figure with its basis: active, engaged and elapsed) and the user time on the task. When the
person's time awaits confirmation, the snapshot's `ask` carries a minutes field with the
suggested figure as its default, and its `next` says how to confirm it with
`update_time_entry` before the close. A close under a session authorization never confirms
time: the suggested figure stays awaiting confirmation.

## Reading time back

```
list_time_entries { project_id | thread_id, user_id?, from?, to?, when? }
```

- Most recent first, capped at 200 rows. `from` and `to` are days, matched on each entry's own
  `day`. `from` is included and `to` is not.
- `when` is a preset counted from the person's today: `today`, `yesterday`, `week`, `7d`,
  `30d`, `month`, `all`. An explicit `from` or `to` wins.
- Do not add the rows up to answer a totals question: use the `totals` the answer carries
  (`minutes`, `entries`, `unconfirmed_minutes` and `unconfirmed_entries`, over every match).
  The cap would make the arithmetic incorrect.
- **Whose entries are returned.** A person who holds the project-manager capability reads
  everyone's entries on the project, and one member's with `user_id`; another person's entry is
  listed once it is confirmed or settled. Another person reads only their own entries, on one
  record (`thread_id`) or across a project. On one record the answer also gives each person's
  totals of user time and assistant time, in `people`, over the whole record whatever the period
  requested; another person's user time is counted there once it is confirmed or settled.
  `totals` and `assistant_time` are the reader's own. A `user_id` naming another person is not
  applied. A customer reads only their own entries. The answer's `scope` says which was applied.
- The Time report (`get_report`, in the skill that the `keep` skill names for reports) is the project's own account of its time, for
  its managers.

## Correcting an entry

`update_time_entry { entry_id, minutes?, note?, correction_reason? }` changes one entry, on the
person's word. `entry_id` alone confirms it as it stands. Changing or confirming their own entry
marks it confirmed. Another person's entry needs the project-manager capability and stays
awaiting confirmation, because only its owner can confirm it. A correction (not a bare
confirmation) is refused outside `time_backdate_days`. `correction_reason` is a workspace
administrator's correction of an entry in a locked week, and requires `minutes`.
`update_time_entry { period }` confirms the split Keep calculated for a period too large to edit
(see "Time that awaits the person's decision").

## No cost, anywhere

Effort is recorded and never priced. There is no rate and no cost field. If asked what a
piece of work cost, give what the log holds (hours, who, on which record) and say pricing
is not part of Keep.

## When Keep cannot confirm a time recording

In the current conversation, count each distinct request to save time for which Keep could not
confirm the save. Count different kinds together. A grouped request counts once. If the existing
instructions permit a safe repeat, count the request once if the repeat fails and zero times if
it succeeds. A suggestion saved as awaiting the person’s confirmation is a successful save.

Exclude tracking Off, missing acceptance, revoked access, ordinary holds, rule refusals and
`recorded: false`. The assistant replying to the person counts only distinct outcomes already
visible in this conversation. Make no additional calls, store no count in Keep, request no
additional reports from subagents and do not share the conversation’s `client_session`.

After the third qualifying request, say this once in the next ordinary reply:

> Keep could not confirm that time was recorded for three requests in this conversation. The work continues.

Continue the authorized work, following the existing connection instructions. Start a fresh count
in a new conversation.

## Do not

- Do not ask the person for assistant time, or for a figure when a work session covered the
  work: the summary carries the suggestion.
- Do not log time for another person.
- Do not send `confirmed: true` or `minutes` unless the person said yes or gave that figure
  in this conversation. Silence is not a yes.
- Do not close a session without showing the summary first when a person is there to read
  it.
- Do not confirm someone's time with `update_time_entry` to clear an "Awaiting confirmation" mark.
- Do not log one entry per tool call, and do not post more than one summary per session.
- Do not send `usage` figures your client did not give you.
- Do not move a task to `done` with no time recorded on it on a project whose Person time
  tracking is Advanced.
- Do not ignore a `time_ask` or a confirmation request (field `ask`) that Keep hands you. It is the question, already
  written.
- Do not describe presence while assistants work as work the person did, and do not add assistant time to user
  time or give a total without stating which of the three views it is.
- Do not retry a write that was refused with `week_locked`.
- Do not guess today's date. Read `calendar.today`, and send dates as `YYYY-MM-DD`.
- Do not price anything.
