# The connection: restoring it, and keeping the plugin up to date

## When Keep is not connected

Keep is not connected when its tools are not among your tools, or when a Keep call fails
because the connection is not established, the sign-in has expired, or the sign-in was
refused. In that case:

1. Do not retry the call, and do not describe the work as recorded.
2. State to the person: "Keep is not connected." Then give the one step for the assistant
   in use, in these words:
   - **Claude Code:** "Run /mcp, select the Keep server and complete sign-in."
   - **Claude (claude.ai and the Claude desktop application):** "Open Settings ›
     Connectors, select Keep and select Connect."
   - **Codex:** "Open Settings › MCP servers, select Keep and select Authenticate."
   - **Any other assistant:** "Open the list of MCP servers in the assistant's settings,
     select Keep and sign in with your Keep account."
3. Continue the work without Keep only if the person agrees.

**Keep listed twice.** In Claude, Keep can be listed twice: once as the Keep connector and
once through the Keep plugin. Both reach the same Keep. If the person sees two entries, or
one is connected and the other is not, state: "Keep is listed twice. Use one entry and
remove the other." Neither entry holds data of its own. Removing one entry does not delete any data.

## When Keep cannot verify the request limit

A Keep call may be refused with the sentence "Keep cannot verify the request limit at present,
so the request was not processed. Repeat the request after 30 seconds." (`rate_limiter_unavailable`,
JSON-RPC code -32030, `retry_after_ms` in the refusal's data). Keep is connected: the refusal
occurs before the tool runs, so no record was created or modified. In that case:

1. Wait for the interval that the refusal states (`retry_after_ms`, or the seconds in its
   sentence), then repeat the same call once, with the same arguments. This applies to a change
   as well as to a read, because the refused call created or modified no record.
2. If the repetition is refused in the same way, do not repeat the call again. State Keep's
   sentence to the person, and do not describe the work as recorded.
3. This is not the refusal of a request over a limit ("You have reached the request limit",
   JSON-RPC code -32029). Repeat that request only after the interval it states.

## When Keep is connected

In Claude Code and Codex, the Keep plugin verifies the connection at the first prompt of each
session; in Cursor, its instruction asks you to make the verification at the start of your
first reply in the session. In the Code tab of the Claude desktop application, the Keep
plugin does not run this verification. When it reports "Keep is connected as" a person, state
that statement to the person once, in one line, and do not repeat it in the same session.

## When the Keep plugin is out of date

In Claude Code and Codex, the Keep plugin sends its version to Keep at the first prompt of
each session; in Cursor, the plugin's instruction asks you to send the version in that
verification, at the start of your first reply in the session. When a newer version is
published, Keep adds a statement that begins "The Keep plugin in this assistant is out of
date", with the installed version, the current version and the update step for the assistant
in use. State that statement to the person once, after the connection statement, in Keep's
words, and do not repeat it in the same session. Do not update the plugin on the person's
behalf. When Keep adds no such statement, the plugin is current: say nothing about its
version.

## At the start of a conversation: the verification and the identifier

When no statement from Keep is in your context at the first use of Keep in a conversation (the
plugin did not make its verification, or the assistant in use does not make one), make the
same verification yourself, once per conversation: call `connection_status` with `plugin_version`
set to the version that SKILL.md states and `client` set to the assistant in use (`claude-code`,
`claude`, `codex`, `chatgpt`, `cursor` or `vscode`; for any other assistant, omit `client`). State the
connection statement it returns and, when it states that the plugin is out of date, its update
step, and ask the person to update the plugin before the work continues. In Claude Code, a
missing statement also means that the plugin did not run its own verification in this session,
so it did not report the person's prompts and answers: Keep measures the assistant time from
Keep's calls, and you report each prompt of the person as the `keep-time` skill states. State this to the
person once, in one line.

The same call returns `client_session`: the identifier that Keep issues for this conversation.
An identifier that Keep issues begins with `kcs_`. Retain it for the whole conversation and send it,
unchanged, as `client_session` on every later Keep call, reads included, and on each `code` and
`use_tool` call in Code Mode. Keep then records the calls of the conversation as one assistant run.

- **The Keep plugin's identifier.** When the Keep plugin's statement is in your context, it gives
  you the session's identifier ("send client_session with the value …"). Send that value as
  `client_session` on every Keep call instead, and do not call `connection_status` for another.
- **Never invent or alter an identifier.** Send only the one Keep issued or the one the Keep
  plugin gave you. A `start_work` that carries no `client_session` returns one: send that one
  from then on.
- **`client_session_not_issued`.** The call was refused because the identifier was not issued for
  this connection, for example after the connection was revoked and connected again. Call `connection_status`
  without `client_session` to obtain a new one, and repeat the call with it.
- **`client_session_unavailable`.** Keep cannot verify an identifier on this connection at
  present. Repeat the call without `client_session`, as the refusal states.
- **A conversation that only reads records no time.** A question or a report that changes no
  record and opens no work session records no assistant time and leaves nothing to settle,
  provided that no work session of the person is open while it reads; a read made while one is
  open counts toward that session's time. Once the conversation changes a record or opens a
  work session, its time is recorded.

## Subagents, and conversations you start

- **A subagent shares this conversation's Keep session**: the same
  `client_session` and the same work session, so its time accumulates into this conversation's
  work. In its brief:
  - give it this conversation's `client_session` and the `session_id` of the work session that is currently
    open, and a `client_agent` label that names its role (for example `reviewer`: letters, digits
    and `-`, `_`, `.` or `:`, up to 64 characters), and instruct it to send both on each Keep call;
  - instruct it to call `checkpoint_work` on that work session at each completed step, with its
    commits;
  - instruct it never to call `stop_work`, `pause_work` or `start_work`: with the same
    `client_session`, any of them would close or switch this conversation's work session. Only you
    end or pause the work session, and only you decide that the work moves to another record;
  - instruct it to tell you when a checkpoint answers `resume`, so that you start work again;
  - instruct it never to send `confirmed` or `minutes`.

  Keep records the subagent's calls as its own run within this conversation, beside the
  conversation's run. It never reports the person's prompts: the person acts in this conversation.
  It returns its result to you.
- **A separate assistant session** (for example, a new session of your client started from this
  one, a cloud session, or another conversation) is a conversation of its own: instruct it to
  call `connection_status` itself, to send the `client_session` it receives on each of its calls,
  and to open its own work session on its own record. It may send this conversation's
  `client_session` as `parent_session`, which Keep records as a link only. Its assistant time is
  its own, and it records no user time unless the person acts in it directly.
- **No figure in a brief.** Never pass a figure of time or `usage` to a subagent or a
  conversation that its client did not report; Keep calculates assistant time from the calls.

## Keeping the Keep plugin up to date

Claude Code installs a new version of a plugin automatically only when automatic updates
are enabled for the marketplace the plugin was installed from. For a marketplace the person
added, they are disabled until the person enables them. If the person asks how to keep the
Keep plugin up to date, state:

"Run /plugin, open Marketplaces, select keep-plugin and enable automatic updates."

A new version takes effect in the next session, or after /reload-plugins. To install an
update immediately: "Run /plugin, open Installed, select Keep and select Update now."
