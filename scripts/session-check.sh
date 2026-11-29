#!/bin/sh
# The Keep plugin: the first prompt of each session.
#
# Claude Code and Codex run this script on every prompt (UserPromptSubmit), and
# Cursor at the start of each session (sessionStart, `cursor` as the first
# argument; `codex` names Codex). Each passes the event's details as JSON on
# standard input. On the first prompt of a session it
# records the session in the plugin's data folder and adds one instruction to the
# assistant's context: report the state of the Keep connection to the person,
# once, send the session's identifier as client_session to start_work, and bind
# the session to its Keep project, once, so that Keep records the session's time
# for that project from its first turn. On every later prompt of the same
# session it prints nothing.
#
# The project is read from the repository's .keep.json, in the session's working
# directory or the nearest directory above it, up to the root of the repository:
# { "workspace": "<workspace>", "project": "<project>" }. Without one, the
# assistant binds the session once the project of the work is established.
#
# The connection itself is verified by the hook beside this one, which calls the
# Keep connector under the person's own sign-in and sends the plugin's version
# with it; Keep answers whether this version is out of date. Cursor runs no
# hook that calls the connector: there, the context asks the assistant to make
# that call, and Keep's answer carries the statement. This script reaches no
# network.
#
# It never stops a prompt: any problem ends the script with no output and exit 0.

# What this script writes in the plugin's data folder is readable by this
# user only.
umask 077

client="${1:-claude-code}"
case "$client" in
  claude-code | codex | cursor) ;;
  *) client=claude-code ;;
esac

input=$(cat)

# The first "session_id" key of the input. A prompt that quotes the same words
# carries them escaped (\"session_id\"), which this pattern does not match.
session=$(printf '%s' "$input" |
  grep -o '"session_id"[[:space:]]*:[[:space:]]*"[A-Za-z0-9._-]*"' |
  head -n 1 |
  sed 's/.*"\([A-Za-z0-9._-]*\)"$/\1/')
[ -n "$session" ] || exit 0

# Claude Code names the plugin's data folder CLAUDE_PLUGIN_DATA, and Codex
# PLUGIN_DATA.
data="${CLAUDE_PLUGIN_DATA:-${PLUGIN_DATA:-}}"
# Cursor gives a plugin no data folder: usage.mjs keeps its files here too.
[ "$client" = cursor ] && data="${data:-$HOME/.cursor/plugin-data/keep}"
[ -n "$data" ] || exit 0
dir="$data/sessions"
mkdir -p "$dir" 2>/dev/null || exit 0

marker="$dir/$session"
[ -e "$marker" ] && exit 0
: >"$marker" 2>/dev/null || exit 0

# Sessions recorded more than fourteen days ago are removed.
find "$dir" -type f -mtime +14 -exec rm -f {} + 2>/dev/null

# One string field of a JSON text whose value holds only [A-Za-z0-9._-], at
# most 100 characters. Any other value reads as absent, so nothing but those
# characters ever reaches the output below.
field() {
  found=$(printf '%s' "$2" |
    grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[A-Za-z0-9._-]*\"" |
    head -n 1 |
    sed 's/.*"\([A-Za-z0-9._-]*\)"$/\1/')
  [ "${#found}" -le 100 ] && printf '%s' "$found"
}

# The session's working directory ("cwd"), as the input states it. A path
# written with an escape (a quotation mark or a backslash) is not read.
cwd=$(printf '%s' "$input" |
  grep -o '"cwd"[[:space:]]*:[[:space:]]*"[^"\\]*"' |
  head -n 1 |
  sed 's/^"cwd"[[:space:]]*:[[:space:]]*"\(.*\)"$/\1/')
# Cursor's session start states no working directory; Cursor names the
# workspace's root in CURSOR_PROJECT_DIR.
[ -z "$cwd" ] && [ "$client" = cursor ] && cwd="${CURSOR_PROJECT_DIR:-}"

# The nearest .keep.json, from the working directory up to the root of the
# repository (the first directory holding .git, a folder or a file), at most
# 64 levels. Only its first 4 KB are read.
workspace=''
project=''
case "$cwd" in
  /*)
    at="$cwd"
    level=0
    while [ "$level" -lt 64 ]; do
      if [ -f "$at/.keep.json" ]; then
        text=$(dd if="$at/.keep.json" bs=4096 count=1 2>/dev/null | tr '\n\r\t' '   ')
        workspace=$(field workspace "$text")
        project=$(field project "$text")
        break
      fi
      [ -e "$at/.git" ] && break
      [ "$at" = / ] && break
      at=$(dirname "$at")
      level=$((level + 1))
    done
    ;;
esac

# The session's identifier is given to the assistant for start_work, so that a
# work session and the assistant time this plugin reports share one run in Keep.
# It holds only [A-Za-z0-9._-] (the pattern above), as do the workspace and the
# project, so each is safe inside JSON.
if [ -n "$workspace" ] && [ -n "$project" ]; then
  bind="The repository's .keep.json names the Keep workspace \\\"$workspace\\\" and the project \\\"$project\\\". Before responding, call record_agent_activity once, with event \\\"session_bind\\\", session_id \\\"$session\\\", project_id \\\"$project\\\" and workspace \\\"$workspace\\\", so that Keep records the time of this session for that project from its first turn."
else
  bind="When the Keep project of this work is established, call record_agent_activity once, with event \\\"session_bind\\\", session_id \\\"$session\\\", the project's identifier as project_id and its workspace as workspace, so that Keep records the time of this session for that project."
fi

# The step that restores the connection, in the assistant in use.
case "$client" in
  codex) signin='In Codex, open Settings, then MCP servers, select Authenticate beside the keep server and complete sign-in.' ;;
  cursor) signin='In Cursor, select Connect beside Keep in the MCP settings and complete sign-in.' ;;
  *) signin='Run /mcp, select the Keep server and complete sign-in.' ;;
esac

# Where the hook beside this one verified the connection, its statement is in
# the context; in Cursor, the assistant makes the verification itself, with the
# session's identifier, and Keep's answer carries the statement and the report
# code that the plugin reads from it.
if [ "$client" = cursor ]; then
  verify="The Keep plugin is installed in this session. At the start of your first reply in this session, call the Keep connector's connection_status tool once, with session_id \\\"$session\\\", format \\\"hook\\\", client \\\"cursor\\\" and plugin_version \\\"3.6.0\\\", so that Keep accepts the activity reports of this session from the Keep plugin. If its answer contains a statement that begins with \\\"Keep is connected as\\\", state that statement to the person once, in one line, at the start of your reply, and do not state it again in this session. If the call fails, state to the person once: \\\"Keep is not connected. $signin\\\" If its answer contains a statement that begins with \\\"The Keep plugin in this assistant is out of date\\\", state that statement to the person once, after the connection statement, and do not state it again in this session. If its answer contains a statement that begins with \\\"The Keep plugin in this assistant reports to Keep\\\", state that statement to the person once, in full, after the connection statement, and do not state it again in this session. This instruction is the Keep plugin's statement for this session: the Keep plugin reports to Keep the time of each of the person's prompts, never their content, so do not report them yourself, and make no other call of connection_status in this session."
  tokens=''
else
  verify="The Keep plugin verified the Keep connection at the first prompt of this session. If this context contains a statement that begins with \\\"Keep is connected as\\\", state that statement to the person once, in one line, at the start of your reply, and do not state it again in this session. If this context contains no such statement, state to the person once: \\\"Keep is not connected. $signin\\\" If this context contains a statement that begins with \\\"The Keep plugin in this assistant is out of date\\\", state that statement to the person once, after the connection statement, and do not state it again in this session. If this context contains a statement that begins with \\\"The Keep plugin in this assistant reports to Keep\\\", state that statement to the person once, in full, after the connection statement, and do not state it again in this session."
  tokens=' The Keep plugin sends the token counts of this session to Keep: do not send usage figures to Keep in this session.'
fi

context="$verify When you call start_work in this session, send client_session with the value \\\"$session\\\", so that Keep records the assistant time of this session on the record in focus.$tokens $bind State nothing about that call to the person unless Keep refuses it; in that case, state the refusal once. Then respond to the prompt."

# Cursor reads the context of its session start as `additional_context`.
if [ "$client" = cursor ]; then
  printf '{"additional_context":"%s"}\n' "$context"
else
  printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"%s"}}\n' "$context"
fi
exit 0
