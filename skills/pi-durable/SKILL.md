---
name: pi-durable
description: API reference for @earendil-works/pi-durable. Use when identifying its public exports, checking signatures, or writing code against its interfaces.
---

# Pi Durable API reference

`@earendil-works/pi-durable` exposes a conversation, task, document, and storage runtime. This skill catalogs its public library surface without selecting an application architecture, storage backend, execution environment, or model provider.

## Version and authority

Reference baseline and verification details: [VERSION.md](VERSION.md). Read it
when assessing freshness or updating this reference. Match APIs to the installed
version; check the latest published release when available. Checking does not
imply upgrading dependencies. If checking is unavailable, identify the baseline
used.

## Reference files

Paths below are relative to this skill directory.

- [Exports](references/exports.md): all declared package subpaths and their
  exported names, including type-only exports, errors, and constants. Read to
  identify an import or locate its defining source.
- [Interfaces](references/interfaces.md): public object methods, parameters,
  return types, and properties. Read for Harness, Conversation, Submission,
  Session, Tx, task/tool execution, registry, watchers, or Storage operations.
- [Functions](references/functions.md): core factory signatures, extension
  helpers, optional subpath factories, and documented API constraints. Read
  when constructing or calling these APIs.

The reference files link to pinned source. Type aliases and overload details not
reproduced locally remain defined there. Only paths in `package.json.exports`
are package entry points; an export in an internal source file alone does not
make it a package API.

## External types

`Context`, JSON/state types, and SQLite abstractions come from
`@earendil-works/chord`. Model interfaces come from `@earendil-works/pi-ai`.
Telemetry interfaces come from `@earendil-works/pi-telemetry`. These are separate
packages; their complete APIs are outside this skill's scope.
