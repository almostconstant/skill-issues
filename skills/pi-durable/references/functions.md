# Functions and construction

Baseline and verification: [VERSION.md](../VERSION.md).
Signatures below are reference notation, not a standalone TypeScript module.
Optional parameters shown with `?` include source parameters defaulted to `{}`.
Source links provide complete definitions and inferred return types.

## Root factories

Import from `@earendil-works/pi-durable`.

```ts
Harness.open<Tool extends ToolRegistration>(
  storage: Storage,
  options: HarnessOptions<Tool>,
  context: Context,
): Promise<Harness>

createSession(
  storage: Storage,
  options?: {
    readonly now?: () => number;
    readonly documentRetentionMs?: number;
    readonly setTimer?: SetTimer;
  },
): Session

createRegistry<Tool extends ToolRegistration = ToolRegistration>(): Registry<Tool>

defineTask<I, S extends { phase: string }, R, H extends object = object>(
  definition: TaskDefinition<I, S, R, H>,
): Task<I, S, R, H>

defineEntry<D extends JsonValue = never>(kind: string): Entry<D>

configure(tx: Tx, conversationId: ConversationId, change: AgentChange): Promise<void>

watchEvents(
  harness: Harness,
  conversationId: ConversationId,
  context: Context,
): Promise<AgentEventStream>
```

Sources: [Harness](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/harness.ts),
[Session](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/session/session.ts),
[registry](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/registry.ts),
[tasks](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/tasks.ts),
[entries](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/entries.ts),
[configuration](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/agent.ts),
[events](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/events.ts).

## Document factories

`defineDoc<T extends JsonObject>(definition)` has four public overloads:

| Definition | Return |
|---|---|
| `CommonDocDefinition<T> & { readonly scope: "session" }` | `SessionDocToken<T>` |
| `CommonDocDefinition<T> & LatestConversationSemantics` | `ConversationDocToken<T>` |
| `CommonDocDefinition<T> & RewindableConversationSemantics` | `RewindableConversationDocToken<T>` |
| `CommonDocDefinition<T> & { readonly scope: "task" }` | `TaskDocToken<T>` |

`defineDocFamily<T extends JsonObject, I extends JsonValue>(definition)` has
corresponding overloads returning `SessionDocFamilyToken<T, I>`,
`ConversationDocFamilyToken<T, I>`, `RewindableConversationDocFamilyToken<T, I>`,
or `TaskDocFamilyToken<T, I>`. Its definition uses a seed-based `initial(seed: I)`.
Family access includes a string key; scope determines whether an owner ID is
required. See the full overloads in
[documents.ts](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/documents.ts)
and token/definition types in
[types.ts](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

## Extension helpers

Import from `@earendil-works/pi-durable`.

```ts
defineExtension<Tool extends ToolRegistration = ToolRegistration>(
  extension: Extension<Tool>,
): Extension<Tool>

defineTool<TParameters extends TSchema, TDetails extends JsonValue = JsonValue>(
  tool: ToolRegistration<TParameters, TDetails>,
): ToolRegistration<TParameters, TDetails>

section<Tool extends ToolRegistration = ToolRegistration>(
  key: string,
  render: PromptSection<Tool>["render"],
  options?: { readonly tag?: boolean },
): PromptSection<Tool>

hook<K extends AnyTask>(task: K, handlers: Partial<HooksOf<K>>): HookRegistration

wrapTool<Tool extends ToolRegistration>(
  tool: Tool,
  wrapper: (tool: Tool) => Tool,
): Wrap<Tool>

wrapSection<Tool extends ToolRegistration = ToolRegistration>(
  key: string,
  wrapper: (section: PromptSection<Tool>) => PromptSection<Tool>,
): Wrap<Tool>
```

Source: [define.ts](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/define.ts).

## Tool and image factories

Paths below are suffixes of `@earendil-works/pi-durable`.
`ToolRegistration<…>` below denotes a registration parameterized by the
factory's schema and, where present, details type; it is not an exact generic
signature. The entry-point source links in [Exports](exports.md) lead to those
schemas, option types, and inferred return types.

| Import suffix | Call | Return |
|---|---|---|
| `/tools` | `createReadTool(options?: ReadToolOptions)` | `ToolRegistration<…>` |
| `/tools` | `createWriteTool()` | `ToolRegistration<…>` |
| `/tools` | `createEditTool()` | `ToolRegistration<…>` |
| `/tools` | `createBashTool(options?: BashToolOptions)` | `ToolRegistration<…>` |
| `/tools` | `createPowerShellTool(options?: PowerShellToolOptions)` | `ToolRegistration<…>` |
| `/tools` | `createCodingTools(options?: ReadToolOptions)` | Extension containing `read`, `write`, `edit`, `bash` |
| `/codemode` | `createCodemodeTool(options: CodemodeToolOptions)` | `ToolRegistration<…>` |
| `/codemode` | `createCodemodeExtension(options: CodemodeToolOptions)` | `Extension` |
| `/tool-search` | `createToolSearchTool()` | Tool registration |
| `/tool-search` | `createToolSearchExtension()` | Extension |
| `/images` | `createPhotonImages(wasm: SyncInitInput)` | `ImageProcessor` |
| `/images/node` | `createNodePhotonImages(options?: NodePhotonImagesOptions)` | `Promise<ImageProcessor>` |
| `/images/cloudflare` | `createCloudflarePhotonImages()` | `ImageProcessor` |

`CodingTools` is the value returned by `createCodingTools()` with default options.
`ImageProcessor` and its related types are exported from `/tools`.

## Storage construction

The [Storage interface](interfaces.md) defines shared persistence methods.
Concrete classes can expose additional methods; their pinned implementations
are authoritative for those methods.

| Import suffix | Construction | Return |
|---|---|---|
| Root or `/storage/memory` | `new MemoryStorage()` | `MemoryStorage` |
| `/storage/indexeddb` | `IndexedDbStorage.open(name: string, options?: IndexedDbStorageOptions)` | `Promise<IndexedDbStorage>` |
| `/storage/jsonl` | `JsonlStorage.open(directory: string, fs: FileSystem, context: Context, options?: JsonlStorageOptions)` | `Promise<JsonlStorage>` |
| `/storage/jsonl/node` | `openNodeJsonlStorage(directory: string, context: Context, options?: JsonlStorageOptions)` | `Promise<JsonlStorage>` |
| `/storage/sqlite` | `SqliteStorage.open(db: SqliteDatabase, options?: SqliteStorageOptions)` | `Promise<SqliteStorage>` |
| `/storage/sqlite/node` | `openNodeSqliteStorage(path: string, options?: NodeSqliteStorageOptions)` | `Promise<SqliteStorage>` |
| `/storage/sqlite/cloudflare` | `openDurableObjectSqliteStorage(storage: DurableObjectSqliteStorage, options?: SqliteStorageOptions)` | `Promise<SqliteStorage>` |

Sources: [memory](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/memory.ts),
[IndexedDB](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/indexeddb.ts),
[JSONL](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/jsonl/storage.ts),
[SQLite](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/sqlite/storage.ts).
Adapter entry-point links are in [Exports](exports.md).

## Other entry points

- `/env`: result helpers, filesystem/process interfaces, errors, decoding, and
  line scanning. `/env/node` exports the `NodeExecutionEnv` implementation.
- `/storage/sqlite`: migration APIs. Node and Cloudflare subpaths also re-export
  Chord database APIs.
- `/testing`: environment/storage conformance suites, assertion adapters,
  benchmark constants, and dataset helpers.

All exported names and defining source links are in [Exports](exports.md).
Consult those definitions for signatures not reproduced here.

## Documented constraints

These are library semantics, not application recommendations.

- `Context` supplies cancellation and telemetry. Cancelling a wait cancels that
  wait, not the underlying durable work.
- A `Session.commit()` callback reads through its `Tx`. Calling Session/runtime
  reads inside the callback can wait on the mutation line held by that callback.
- Session commit/close listeners are synchronous. Their contract prohibits
  blocking or calling Session APIs.
- Storage read errors fail the Session except when the error is
  `StorageRequestError` or the read's context was cancelled; those errors reject
  only that call. Errors from `commit()` and `mintId()` are not exempt.
  `Session.closed` reports closure or failure; a failed Session is reopened from
  storage rather than reused.
- A tool's restart behavior depends on its `replay` declaration. `replay: "safe"`
  permits replay; it does not provide external-effect idempotency.
- Built-in filesystem/process tools require an execution environment. They are
  not automatically installed by importing the package.

Sources: [Session and Storage contracts](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts),
[storage failure guard](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/session/session.ts#L1091-L1112),
[harness contracts](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts),
[README](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/README.md).
