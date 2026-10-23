# Package exports

Baseline and verification: [VERSION.md](../VERSION.md).

Names below are copied from public entry-point declarations. `export type` and
inline `type` mark type-only exports. Other exports can provide values, types,
or both. Follow each source link for definitions and overloads.

## `@earendil-works/pi-durable`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/index.ts).

```ts
export { defineDoc, defineDocFamily } from "./documents.ts";
export {
	AssistantEntry,
	CompactionEntry,
	defineEntry,
	ResetEntry,
	SystemEntry,
	ToolResultEntry,
	UserEntry,
} from "./entries.ts";
export { ConversationBusy, ReadAfterWrite, SessionFailed, StorageRequestError } from "./errors.ts";
export {
	AgentDoc,
	configure,
	DEFAULT_COMPACTION_POLICY,
	DEFAULT_PROGRESS_POLICY,
	DEFAULT_RESTART_LIMIT,
	DEFAULT_RETRY_POLICY,
} from "./harness/agent.ts";
export {
	type CompactionCheckpoint,
	type CompactionInput,
	CompactionTask,
	type SummaryRequest,
} from "./harness/compaction.ts";
export { defineExtension, defineTool, hook, section, wrapSection, wrapTool } from "./harness/define.ts";
export {
	type AgentEvent,
	type AgentEventStream,
	type MessageChange,
	type SnapshotEvent,
	type ToolEventCall,
	watchEvents,
} from "./harness/events.ts";
export {
	type GenerationCheckpoint,
	type GenerationInput,
	type GenerationResult,
	GenerationTask,
} from "./harness/generation.ts";
export { DEFAULT_HARNESS_IDENTITY, Harness } from "./harness/harness.ts";
export { InboxDoc, type InboxItem, type InboxState } from "./harness/inbox.ts";
export {
	type CompactionFailure,
	type CompactionStatus,
	LiveDoc,
	type LiveState,
	type NestedToolSlot,
	type NestedToolSummary,
	type ToolSlot,
} from "./harness/live.ts";
export { ProviderDoc, type ProviderState } from "./harness/provider.ts";
export { createRegistry } from "./harness/registry.ts";
export type { BlockedReason } from "./harness/scheduler.ts";
export type { TaskGraph, TaskGraphNode, TaskGraphState, TaskGraphWatch } from "./harness/task-graph.ts";
export { DURABLE_TELEMETRY_SCHEMA } from "./harness/telemetry.ts";
export {
	NestedCallDoc,
	type NestedCallState,
	ToolTask,
	type ToolTaskCheckpoint,
	type ToolTaskInput,
	type ToolTaskResult,
} from "./harness/tool.ts";
export type {
	AfterFailedRun,
	Agent,
	AgentChange,
	AgentState,
	AnyTask,
	CompactionHooks,
	CompactionPolicy,
	CompactionReason,
	CompactionResult,
	CompactionSettings,
	ContextView,
	Conversation,
	ConversationAbortOptions,
	ConversationCreateOptions,
	ConversationHandle,
	ConversationInit,
	ConversationRetryPolicy,
	ConversationStreamOptions,
	ConversationWatch,
	EnvTarget,
	Extension,
	GenerationHooks,
	HarnessInspection,
	HarnessOptions,
	HarnessSettings,
	HookApi,
	HookRegistration,
	HookResult,
	HooksOf,
	InputEntry,
	InputSubmissionDraft,
	ModelRef,
	NestedToolExecutionResult,
	ProgressPolicy,
	PromptInput,
	PromptSection,
	QueueMode,
	Registry,
	RegistryReader,
	RegistrySnapshot,
	Settings,
	SettledSubmissionRecord,
	SettledTask,
	Submission,
	SubmissionDraft,
	TaskInspection,
	ToolControl,
	ToolDiagnostic,
	ToolExecutionApi,
	ToolExecutionMode,
	ToolExecutionResult,
	ToolHookCall,
	ToolHooks,
	ToolRegistration,
	UserInput,
	Wake,
	Wrap,
} from "./harness/types.ts";
export { UsageDoc, type UsageState } from "./harness/usage.ts";
export type { ConversationView } from "./harness/view.ts";
export { createSession } from "./session/session.ts";
export { MemoryStorage } from "./storage/memory.ts";
export { defineTask } from "./tasks.ts";
export type {
	CheckpointInfo,
	CommitChange,
	CommitPublication,
	CommonDocDefinition,
	ContextEdit,
	ConversationDocFamilyToken,
	ConversationDocToken,
	ConversationId,
	ConversationOwnership,
	ConversationQuery,
	ConversationRecord,
	Cursor,
	DocDefinition,
	DocFamilyDefinition,
	DocFamilyToken,
	DocToken,
	DocumentAddress,
	DocumentCommitChange,
	DocumentContent,
	DocumentCopySource,
	DocumentCreate,
	DocumentId,
	DocumentObserver,
	DocumentPoint,
	DocumentQuery,
	DocumentReader,
	DocumentRecord,
	DocumentSemantics,
	DocumentState,
	DocumentWatch,
	Entry,
	EntryDraft,
	EntryId,
	EntryQuery,
	EntryRecord,
	HookRunner,
	HostCallback,
	Id,
	JoinPolicy,
	JsonObject,
	LatestConversationSemantics,
	NextTaskState,
	Page,
	PhaseHandler,
	ReportFrom,
	ReportInfo,
	ReportTask,
	RewindableConversationDocFamilyToken,
	RewindableConversationDocToken,
	RewindableConversationSemantics,
	RunningTask,
	ScanOrder,
	Seq,
	Session,
	SessionDocFamilyToken,
	SessionDocToken,
	SessionEnd,
	SetTimer,
	Storage,
	StorageWrite,
	StoredDocument,
	SubmissionCreate,
	SubmissionId,
	SubmissionQuery,
	SubmissionRecord,
	SubmissionSettlement,
	TableCommitChange,
	Task,
	TaskDefinition,
	TaskDocFamilyToken,
	TaskDocToken,
	TaskId,
	TaskOptions,
	TaskOutcome,
	TaskOutcomeError,
	TaskOwnership,
	TaskQuery,
	TaskRecord,
	TaskRuntime,
	TaskState,
	Tx,
	TypedEntry,
	TypedEntryDraft,
	WatchEnd,
	WatchHandle,
} from "./types.ts";
export { ROOT_CONVERSATION_ID } from "./types.ts";
```

## `@earendil-works/pi-durable/env`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export { rangeDecoder, StreamDecoder, startsWithBom } from "./decode.ts";
export { LineScanner } from "./line-scan.ts";
```

Direct declarations:

- `Result` — type.
- `ok` — function.
- `err` — function.
- `getOrThrow` — function.
- `getOrUndefined` — function.
- `toError` — function.
- `FileKind` — type.
- `FileErrorCode` — type.
- `FileError` — class.
- `ExecutionErrorCode` — type.
- `ExecutionError` — class.
- `FileInfo` — interface.
- `TextLine` — interface.
- `TextLineReader` — interface.
- `BinaryReader` — interface.
- `WatchTarget` — interface.
- `WatchChange` — type.
- `FileWatcher` — interface.
- `LineScan` — interface.
- `DirReader` — interface.
- `ListFilesOptions` — interface.
- `FileListEntry` — interface.
- `FileListing` — interface.
- `FileSystem` — interface.
- `ShellSpillOptions` — interface.
- `ShellExecResult` — interface.
- `ShellExecOptions` — interface.
- `ShellOutputWindow` — interface.
- `ShellOutputSkip` — interface.
- `ShellOutputInfo` — interface.
- `Shell` — interface.
- `ExecutionEnv` — interface.

## `@earendil-works/pi-durable/env/node`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/node.ts).

```ts
export type { NodeWatchOptions } from "./node-watch.ts";
```

Direct declarations:

- `NodeExecutionEnv` — class.

## `@earendil-works/pi-durable/codemode`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/codemode/index.ts).

```ts
export {
	CODEMODE_MODULE_VERSION,
	CODEMODE_TOOL_NAME,
	type CodemodeGlobal,
	type CodemodeNestedCall,
	CodemodeStoreDoc,
	type CodemodeToolDetails,
	type CodemodeToolInput,
	type CodemodeToolOptions,
	createCodemodeExtension,
	createCodemodeTool,
} from "./codemode.ts";
export { type CodemodeNamespace, DEFAULT_CODEMODE_INLINE_BUDGET } from "./describe.ts";
```

## `@earendil-works/pi-durable/tool-search`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/tool-search/index.ts).

```ts
export {
	createToolSearchExtension,
	createToolSearchTool,
	DEFAULT_TOOL_SEARCH_LIMIT,
	TOOL_SEARCH_TOOL_NAME,
	type ToolSearchToolDetails,
} from "./tool-search.ts";
```

## `@earendil-works/pi-durable/tools`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/tools/index.ts).

```ts
export {
	type BashExecution,
	type BashPrepare,
	type BashToolInput,
	type BashToolOptions,
	createBashTool,
	createPowerShellTool,
	type PowerShellToolInput,
	type PowerShellToolOptions,
} from "./bash.ts";
export { createEditTool, type EditToolDetails, type EditToolInput } from "./edit.ts";
export {
	DEFAULT_IMAGE_LIMITS,
	type ImageLimits,
	type ImageProcessor,
	type PreparedImage,
} from "./image-processor.ts";
export { createReadTool, type ReadToolDetails, type ReadToolInput, type ReadToolOptions } from "./read.ts";
export { createWriteTool, type WriteToolInput } from "./write.ts";
```

Direct declarations:

- `createCodingTools` — function.
- `CodingTools` — const.

## `@earendil-works/pi-durable/images`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/images/index.ts).


Direct declarations:

- `createPhotonImages` — function.

## `@earendil-works/pi-durable/images/node`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/images/node.ts).


Direct declarations:

- `NodePhotonImagesOptions` — type.
- `createNodePhotonImages` — function.

## `@earendil-works/pi-durable/images/cloudflare`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/images/cloudflare.ts).


Direct declarations:

- `createCloudflarePhotonImages` — function.

## `@earendil-works/pi-durable/storage/memory`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/memory.ts).


Direct declarations:

- `PreparedMemoryCommit` — interface.
- `MemoryStorage` — class.

## `@earendil-works/pi-durable/storage/indexeddb`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/indexeddb.ts).

```ts
export type { IndexedDbStorageOptions };
```

Direct declarations:

- `IndexedDbStorage` — class.

## `@earendil-works/pi-durable/storage/jsonl`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/jsonl/index.ts).

```ts
export {
	JsonlCorruptionError,
	JsonlStorage,
	type JsonlStorageOptions,
	JsonlStoragePoisonedError,
} from "./storage.ts";
```

## `@earendil-works/pi-durable/storage/jsonl/node`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/jsonl/node.ts).

```ts
export { JsonlStorage, type JsonlStorageOptions } from "./storage.ts";
```

Direct declarations:

- `openNodeJsonlStorage` — function.

## `@earendil-works/pi-durable/storage/sqlite`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/sqlite/index.ts).

```ts
export type { SqliteDatabase, SqliteExecutor, SqliteValue } from "@earendil-works/chord/sqlite";
export {
	applySqliteMigrations,
	CURRENT_SQLITE_SCHEMA_VERSION,
	SQLITE_MIGRATIONS,
	type SqliteMigration,
} from "./migrations.ts";
export { SqliteStorage, type SqliteStorageOptions } from "./storage.ts";
```

## `@earendil-works/pi-durable/storage/sqlite/cloudflare`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/sqlite/cloudflare.ts).

```ts
export { DurableObjectSqliteDatabase, type DurableObjectSqliteStorage } from "@earendil-works/chord/sqlite/cloudflare";
```

Direct declarations:

- `openDurableObjectSqliteStorage` — function.

## `@earendil-works/pi-durable/storage/sqlite/node`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/storage/sqlite/node.ts).

```ts
export {
	NodeSqliteDatabase,
	type NodeSqliteDatabaseOptions,
	openNodeSqliteDatabase,
} from "@earendil-works/chord/sqlite/node";
```

Direct declarations:

- `NodeSqliteStorageOptions` — type.
- `openNodeSqliteStorage` — function.

## `@earendil-works/pi-durable/testing`

[Entry-point source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/testing/index.ts).

```ts
export { createExpectAssertions, type ExpectLike } from "./assertions.ts";
export { createEnvConformance } from "./env-conformance.ts";
export { registerEnvConformance, registerStorageConformance, type StorageConformanceRunner } from "./runner.ts";
export {
	STORAGE_MEMORY_SCALES,
	STORAGE_READ_BENCHMARKS,
	STORAGE_WRITE_BENCHMARKS,
	type StorageBenchmarkDataset,
	type StorageBenchmarkScale,
	type StorageReadBenchmark,
	type StorageWriteBenchmark,
	seedStorageBenchmark,
	seedStorageWriteBenchmark,
	storageBenchmarkPrimaryRecordCount,
	TIMING_SCALE,
} from "./storage-benchmark.ts";
export { createStorageConformance } from "./storage-conformance.ts";
export type {
	EnvConformanceAssertions,
	EnvConformanceCase,
	EnvConformanceOptions,
	EnvConformanceProvider,
	StorageConformanceAssertions,
	StorageConformanceCase,
	StorageConformanceOptions,
	StorageConformanceProvider,
} from "./types.ts";
```

## `@earendil-works/pi-durable/package.json`

[Package metadata](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/package.json).
