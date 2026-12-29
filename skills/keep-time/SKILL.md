---
name: keep-time
description: Track time in Keep: work sessions, assistant time and user time, the summary and its confirmation, and recorded or corrected entries. Use when tracking, recording, reading or correcting time.
---

# Time in Keep

This skill is loaded from the `keep` skill, which holds the rules that every Keep skill shares: the
connection and the conversation's `client_session`, the Keep session that a subagent shares, the record
named in every commit, and the rule that time is recorded as the work proceeds. Load `keep` first and
follow those rules as it states them; this skill does not repeat them.

## Keep track of time

Keep records two kinds of time, separately. **Assistant time** is your work: Keep calculates it, from each turn and
subagent when the Keep plugin reports them in your client, otherwise from your calls. Never ask the person for it.
**User time** is the person's own time: Keep only suggests it, from their own acts, and the person confirms or modifies
it. When the Keep plugin asks you to associate the session with its project, do so once. While Keep is in use
without the plugin's statement, only the receiving assistant reports each direct message from the person once on receipt, even during a turn, each answer to a question card, and the number of words of its own answer.
Follow [the reporting instructions](references/time.md). Assistant time and token counts are provisional
estimates, calculated from the recorded compute and the data available.

1. **Start.** Call `start_work` with the record's `thread_id` and the conversation's `client_session` before the first
   change, and again when the work moves to another record. Retain its `session_id`. A task moves to In progress and is
   assigned to the person if nobody holds it. If it answers `held_by_other`, say who holds it and ask; do not take it.
2. **Checkpoint.** Call `checkpoint_work` at each finished step, with one line (`note`, past tense) and your commits
   (`commits`: `sha`, `message`, `repo` as `owner/name`). When the answer carries `resumed_from`, use the
   `session_id` it returns in later calls; when it carries `resume`, call `start_work` again.
3. **At the end of each piece of work** (a step the person asked for is delivered, a natural break, a long wait, every
   move to Review or Done), call `stop_work` (or `pause_work`) with `preview: true` and a `summary` of what the session
   achieved; it writes nothing. Show `proposal.text` exactly as returned and wait for the person's answer.
4. **Record their answer** with `as_of` from the preview's `preview_as_of`. When the preview returns `preview_ref`,
   pass it unchanged with `confirmed: true`. If the person modifies the figure, add `minutes`
   or their `allocation`. If Keep refuses a missing or stale reference, show a new preview and ask again.
   If no response is received, or no user time is suggested, close with `as_of` and omit `confirmed`, `minutes`,
   `allocation` and `preview_ref`. If the work continues, call `start_work`.

- **Never invent minutes.** `confirmed: true` and `minutes` are the person's words; silence is not a yes. Never send a
  figure of time or `usage` that your client did not give you. For their own work that no session covered, ask for the
  figure and call `log_time` with `confirmed: true`; if they cannot say, estimate, write "estimated" in the `note` and
  leave `confirmed` out.
- If Keep cannot confirm that time was recorded, follow [When Keep cannot confirm a time recording](references/time.md#when-keep-cannot-confirm-a-time-recording).
- Follow the `time` reminder that writes return, and call `get_work_session` if you have lost track.
  Never record user time for someone else, and never price time ([references/time.md](references/time.md)).

[references/time.md](references/time.md) states how time is recorded: the work session and its calls,
assistant time and user time, the summary and the person's confirmation, `log_time` for work that no
session covered, dates, the time of a meeting, the Done gate, reading time back and correcting an entry.
