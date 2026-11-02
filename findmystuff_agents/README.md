# FindMyStuff AI — assistant adapters

Lets AI assistants work with FindMyStuff without being given any power a
person doesn't hand them:

- **Staff assistant (MCP).** A lost-and-found staff member connects an AI
  assistant (Claude Desktop, ChatGPT and others that speak the Model Context
  Protocol) to read the queue, items and claims, set storage bins, retry
  listing an item and close claims nobody answered.
- **Campus agent (A2A).** _Coming in the next milestone:_ a student's campus
  assistant searches handed-in items on their behalf.

This package is a thin translator. It holds no secrets and no data: every
call goes to the FindMyStuff server with the caller's own token, and the
server enforces every rule.

## What a staff assistant can and cannot do

| Can | Cannot (no tool exists, and the server refuses the token) |
|---|---|
| Overview counts, list items, item detail | Release an item to anyone — a person signs every release in the staff console |
| Claim queue and claim status (evidence counts, tier) | Dispose of an item, run retention, export data |
| Set an item's bin | See who a claimant is |
| Retry listing an item not yet listed | Create or revoke tokens |
| Close a claim whose claimant never answered | Use any of the app's own endpoints |

Sealed detail (what makes an item identifiable) and claimants' answers are
sent to the assistant, and so to the AI company behind it, only if the
server setting `agentShareSealedDetail` is `true`. It is off by default.
Every change is written to the audit log as the staff member.

## Get a token

In the app: **Staff console → Assistants → Connect an assistant**. Pick a
name and how long it works (1, 7 or 30 days). The token is shown once; copy
it. Revoke it on the same screen and it stops working immediately. Tokens
also stop after 14 days without use.

The server needs `serverSideSessionKeyHashPepper` (10+ random characters)
in its passwords for tokens to work; without it, the app says assistant
access isn't set up.

## Claude Desktop (local, stdio)

Add to Claude Desktop's `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "findmystuff": {
      "command": "dart",
      "args": ["run", "/path/to/findmystuff_agents/bin/mcp_stdio.dart"],
      "env": {
        "FINDMYSTUFF_URL": "http://localhost:8080/",
        "FINDMYSTUFF_TOKEN": "<your staff assistant token>"
      }
    }
  }
}
```

## Over HTTP (MCP 2026-07-28)

```bash
dart run bin/agents_server.dart
```

serves MCP at `http://127.0.0.1:8095/mcp`. Assistants send their token as
`Authorization: Bearer <token>`; requests without one get `401` with a
bearer challenge, and browser requests from origins not listed in
`AGENTS_ALLOWED_ORIGINS` get `403`. Each request is handled by a fresh
server bound to that caller's token. Settings: `FINDMYSTUFF_URL`,
`AGENTS_HOST` (default `127.0.0.1`), `AGENTS_PORT` (default `8095`),
`AGENTS_ALLOWED_ORIGINS`. Older MCP clients that need the legacy
`initialize` handshake should use the stdio entry point.

Check a running endpoint the way an assistant would:

```bash
dart run tool/smoke_staff.dart <token> http://127.0.0.1:8095/mcp
```

## Tests

```bash
dart test
```

Runs the MCP server over real HTTP against a fake API: the exact tool list
and annotations, calls carrying the caller's own token, refusals coming
back as tool errors, the 401 and 403 checks. The server's rules (scopes,
what agents can't reach, auditing) are tested in
`lost_and_found_server/test/integration/agent_access_test.dart`.
