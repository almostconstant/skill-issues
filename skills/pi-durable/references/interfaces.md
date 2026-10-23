# Public interfaces

Baseline and verification: [VERSION.md](../VERSION.md).

The declarations below preserve source signatures. Documentation comments are
omitted; consult the linked source for semantics. Generic type aliases and
imports are resolved in their source modules. These are reference excerpts,
not a standalone TypeScript module.

## `Submission`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface Submission {
  readonly id: SubmissionId;
  status(context: Context): Promise<SubmissionRecord>;
  wait(context: Context): Promise<SettledSubmissionRecord>;
  abort(context: Context): Promise<"aborted" | "already_placed" | "settled">;
}
```

## `ConversationHandle`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface ConversationHandle {
  readonly id: ConversationId;
  submit(submission: InputSubmissionDraft, context: Context): Promise<Submission>;
  abort(context: Context, options?: ConversationAbortOptions): Promise<void>;
  waitForIdle(context: Context): Promise<void>;
}
```

## `Conversation`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface Conversation {
  readonly id: ConversationId;
  agent(context: Context): Promise<Agent>;
  configure(change: AgentChange, context: Context): Promise<void>;
  submit(submission: SubmissionDraft, context: Context): Promise<Submission>;
  reset(handoff: string | undefined, context: Context): Promise<void>;
  compact(instructions: string | undefined, context: Context): Promise<TaskId<CompactionResult>>;
  commit<T>(change: (tx: Tx) => T | Promise<T>, context: Context): Promise<T>;
  context(context: Context, options?: { readonly at?: EntryId }): Promise<ContextView>;
  entries(
    query: Omit<EntryQuery, "conversationId">,
    limit: number,
    cursor: Cursor | undefined,
    context: Context,
  ): Promise<Page<EntryRecord, Cursor>>;
  fork(at: EntryId, options: ConversationCreateOptions, context: Context): Promise<Conversation>;
  abort(context: Context, options?: ConversationAbortOptions): Promise<void>;
  waitForIdle(context: Context): Promise<void>;
  viewState(context: Context): Promise<AttachedReplicatedState<ConversationView>>;
  watch(context: Context): Promise<ConversationWatch>;
}
```

## `Harness`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface Harness extends Session {
  resume(): void;
  wake(): Wake;
  root(
    context: Context,
    options?: { readonly agent?: AgentChange; readonly init?: ConversationInit },
  ): Promise<Conversation>;
  conversation(id: ConversationId, context: Context): Promise<Conversation | undefined>;
  createConversation(options: ConversationCreateOptions, context: Context): Promise<Conversation>;
  getTask<R>(id: TaskId<R>, context: Context): Promise<TaskRecord<JsonValue, JsonValue, R> | undefined>;
  inspect(context: Context): Promise<HarnessInspection>;
  submission(id: SubmissionId, context: Context): Promise<Submission | undefined>;
  abortSubmission(
    id: SubmissionId,
    context: Context,
    conversationId?: ConversationId,
  ): Promise<"aborted" | "already_placed" | "settled" | "not_found">;
  abortTask(id: TaskId, context: Context): Promise<"marked" | "terminal">;
  retryTask(id: TaskId, context: Context): Promise<void>;
  waitForTask<R>(id: TaskId<R>, context: Context): Promise<SettledTask<R>>;
  waitForIdle(context: Context): Promise<void>;
  usage(context: Context): Promise<UsageState>;
  taskGraph(context: Context): Promise<AttachedReplicatedState<TaskGraph>>;
  watchTaskGraph(context: Context): Promise<TaskGraphWatch>;
}
```

## `ToolExecutionApi`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface ToolExecutionApi<TDetails extends JsonValue = JsonValue> extends DocumentObserver, DocumentReader {
  readonly taskId: TaskId;
  readonly conversationId: ConversationId;
  readonly callId: string;
  readonly registry: RegistrySnapshot;
  agent(context: Context): Promise<Agent>;
  readonly models: Models;
  readonly env: ExecutionEnv | undefined;
  now(): number;
  output(chunk: string | Uint8Array, skipped?: ShellOutputSkip): void;
  readonly outputWindow: ShellOutputWindow | undefined;
  retainedOutput(): { readonly text: string; readonly truncated: boolean };
  diagnostic(diagnostic: ToolDiagnostic): void;
  details(value: TDetails, context: Context): Promise<void>;
  commit<T>(change: (tx: Tx) => T | Promise<T>, context: Context): Promise<T>;
  memo<T extends JsonValue>(name: string, context: Context): Promise<T | undefined>;
  memo<T extends JsonValue>(name: string, candidate: T, context: Context): Promise<T>;
  createTask<I, S extends { phase: string }, R, H extends object>(
    task: Task<I, S, R, H>,
    input: I,
    options: Omit<TaskOptions, "conversationId">,
    context: Context,
  ): Promise<TaskId<R>>;
  getTask<R>(id: TaskId<R>, context: Context): Promise<TaskRecord<JsonValue, JsonValue, R> | undefined>;
  waitForTask<R>(id: TaskId<R>, context: Context): Promise<SettledTask<R>>;
  conversation(id: ConversationId, context: Context): Promise<ConversationHandle | undefined>;
  executeTool(
    name: string,
    args: JsonObject,
    context: Context,
    options?: { readonly key?: string; readonly progress?: boolean },
  ): Promise<NestedToolExecutionResult>;
}
```

## `Extension`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface Extension<Tool extends ToolRegistration = ToolRegistration> {
  readonly name: string;
  readonly tools?: readonly Tool[];
  readonly sections?: readonly PromptSection<Tool>[];
  readonly hooks?: readonly HookRegistration[];
  readonly wraps?: readonly Wrap<Tool>[];
  readonly tasks?: readonly AnyTask[];
}
```

## `RegistrySnapshot`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface RegistrySnapshot<Tool extends ToolRegistration = ToolRegistration> {
  installed(): readonly Extension<Tool>[];
  extension(name: string): Extension<Tool> | undefined;
  tools(): readonly { readonly extension: Extension<Tool>; readonly tool: Tool }[];
  sections(): readonly { readonly extension: Extension<Tool>; readonly section: PromptSection<Tool> }[];
  tasks(): readonly AnyTask[];
  task(name: string): AnyTask | undefined;
}
```

## `RegistryReader`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface RegistryReader<Tool extends ToolRegistration = ToolRegistration> {
  snapshot(): RegistrySnapshot<Tool>;
  subscribe(listener: () => void): () => void;
}
```

## `Registry`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface Registry<Tool extends ToolRegistration = ToolRegistration> extends RegistryReader<Tool> {
  install(extension: Extension<Tool>): void;
  uninstall(extension: Extension): void;
}
```

## `HookApi`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface HookApi extends DocumentReader {
  readonly taskId: TaskId;
  readonly conversationId: ConversationId;
  readonly models: Models;
  memo<T extends JsonValue>(name: string, context: Context): Promise<T | undefined>;
  memo<T extends JsonValue>(name: string, candidate: T, context: Context): Promise<T>;
}
```

## `GenerationHooks`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface GenerationHooks {
  beforeRequest(
    request: { readonly messages: readonly Message[] },
    api: HookApi,
    context: Context,
  ): HookResult<{ readonly messages: readonly Message[] }>;
  afterResponse(message: AssistantMessage, api: HookApi, context: Context): void | Promise<void>;
  onYield(answer: AssistantMessage, api: HookApi, context: Context): HookResult<{ readonly continue: UserInput }>;
  afterTools(assistant: EntryId, results: readonly EntryId[], api: HookApi, context: Context): void | Promise<void>;
}
```

## `ToolHooks`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface ToolHooks {
  beforeTool(
    call: ToolHookCall,
    api: HookApi,
    context: Context,
  ): HookResult<{ readonly arguments?: JsonObject; readonly block?: string }>;
  afterTool(
    call: ToolHookCall,
    result: ToolExecutionResult,
    api: HookApi,
    context: Context,
  ): HookResult<ToolExecutionResult>;
}
```

## `CompactionHooks`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/types.ts).

```ts
export interface CompactionHooks {
  beforeCompact(
    compaction: {
      readonly reason: CompactionReason;
      readonly entries: readonly EntryRecord[];
      readonly messages: readonly Message[];
      readonly firstKept: EntryId;
      readonly instructions?: string;
    },
    api: HookApi,
    context: Context,
  ): HookResult<{ readonly decline: true } | { readonly summary: string }>;
}
```

## `Entry`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface Entry<D extends JsonValue = never> {
  readonly kind: string;
  is(entry: EntryRecord | undefined): entry is TypedEntry<D>;
}
```

## `Task`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface Task<I, S extends { phase: string }, R, H extends object> {
  readonly definition: TaskDefinition<I, S, R, H>;
}
```

## `HookRunner`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface HookRunner<H extends object> {
  each<K extends keyof H>(name: K, invoke: (handler: NonNullable<H[K]>) => void | Promise<void>): Promise<void>;
}
```

## `TaskRuntime`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface TaskRuntime<I, S, R, H extends object> extends DocumentObserver, DocumentReader {
  readonly taskId: TaskId<R>;
  readonly conversationId: ConversationId;
  readonly signal: AbortSignal;
  readonly registry: RegistrySnapshot;
  agent(context: Context): Promise<Agent>;
  readonly settings: Settings;
  readonly models: Models;
  env(context: Context): Promise<ExecutionEnv | undefined>;
  readonly hooks: HookRunner<H>;
  commit(
    change: (
      tx: Tx,
      current: RunningTask<I, S, R>,
    ) => NextTaskState<S, R> | undefined | Promise<NextTaskState<S, R> | undefined>,
    context: Context,
  ): Promise<void>;
  memo<T extends JsonValue>(name: string, context: Context): Promise<T | undefined>;
  memo<T extends JsonValue>(name: string, candidate: T, context: Context): Promise<T>;
  getTask<T>(id: TaskId<T>, context: Context): Promise<TaskRecord<JsonValue, JsonValue, T> | undefined>;
  waitForTask<T>(id: TaskId<T>, context: Context): Promise<SettledTask<T>>;
  abortOwned(id: TaskId, context: Context): Promise<void>;
  ownedTasks(context: Context): Promise<TaskRecord<JsonValue, JsonValue, JsonValue>[]>;
  outcomes<T>(ids: readonly TaskId<T>[], context: Context): Promise<TaskOutcome<T>[]>;
  conversation(id: ConversationId, context: Context): Promise<ConversationHandle | undefined>;
  entry(id: EntryId, context: Context): Promise<EntryRecord | undefined>;
  entry<D extends JsonValue>(token: Entry<D>, id: EntryId, context: Context): Promise<TypedEntry<D> | undefined>;
  context(conversationId: ConversationId, context: Context, options?: { readonly at?: EntryId }): Promise<ContextView>;
  now(): number;
  setTimer(callback: () => void, delayMs: number): () => void;
  report(error: unknown, from?: ReportFrom): void;
  sleepUntil(until: number, checkpoint: S, context: Context): Promise<void>;
}
```

## `Tx`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface Tx {
  conversation(id: ConversationId): Promise<ConversationRecord | undefined>;
  entry(id: EntryId): Promise<EntryRecord | undefined>;
  entry<D extends JsonValue>(token: Entry<D>, id: EntryId): Promise<TypedEntry<D> | undefined>;
  task(id: TaskId): Promise<TaskRecord<JsonValue, JsonValue, JsonValue> | undefined>;
  scanConversations(
    query: ConversationQuery,
    limit: number,
    cursor?: Cursor,
  ): Promise<Page<ConversationRecord, Cursor>>;
  scanEntries(query: EntryQuery, limit: number, cursor?: Cursor): Promise<Page<EntryRecord, Cursor>>;
  latestHeadMarker(conversationId: ConversationId): Promise<(EntryRecord & { readonly head: EntryId }) | undefined>;
  scanTasks(
    query: TaskQuery,
    limit: number,
    cursor?: Cursor,
  ): Promise<Page<TaskRecord<JsonValue, JsonValue, JsonValue>, Cursor>>;
  submissionByRequest(conversationId: ConversationId, requestId: string): Promise<SubmissionRecord | undefined>;
  createConversation(options: { readonly ownership: ConversationOwnership }): Promise<ConversationRecord>;
  forkConversation(
    parentConversationId: ConversationId,
    at: EntryId,
    options: { readonly ownership: ConversationOwnership },
  ): Promise<ConversationRecord>;
  appendEntry(conversationId: ConversationId, value: EntryDraft): Promise<EntryRecord>;
  appendEntry<D extends JsonValue>(
    token: Entry<D>,
    conversationId: ConversationId,
    value: TypedEntryDraft<NoInfer<D>>,
  ): Promise<TypedEntry<D>>;
  createTask<I, S extends { phase: string }, R, H extends object>(
    task: Task<I, S, R, H>,
    input: I,
    options: TaskOptions,
  ): Promise<TaskId<R>>;
  createSubmission(create: SubmissionCreate): Promise<SubmissionRecord>;
  settleSubmission(id: SubmissionId, settlement: SubmissionSettlement): void;
  placeSubmission(id: SubmissionId, entry: EntryId): void;
  doc<T extends JsonObject>(token: SessionDocToken<T>): Promise<Draft<T>>;
  doc<T extends JsonObject>(token: ConversationDocToken<T>, conversationId: ConversationId): Promise<Draft<T>>;
  doc<T extends JsonObject>(token: TaskDocToken<T>, taskId: TaskId): Promise<Draft<T>>;
  doc<T extends JsonObject, I extends JsonValue>(
    token: SessionDocFamilyToken<T, I>,
    key: string,
    seed: I,
  ): Promise<Draft<T>>;
  doc<T extends JsonObject, I extends JsonValue>(
    token: ConversationDocFamilyToken<T, I>,
    conversationId: ConversationId,
    key: string,
    seed: I,
  ): Promise<Draft<T>>;
  doc<T extends JsonObject, I extends JsonValue>(
    token: TaskDocFamilyToken<T, I>,
    taskId: TaskId,
    key: string,
    seed: I,
  ): Promise<Draft<T>>;
  retireDoc<T extends JsonObject>(token: SessionDocToken<T>): Promise<void>;
  retireDoc<T extends JsonObject>(token: ConversationDocToken<T>, conversationId: ConversationId): Promise<void>;
  retireDoc<T extends JsonObject>(token: TaskDocToken<T>, taskId: TaskId): Promise<void>;
  retireDoc<T extends JsonObject, I extends JsonValue>(token: SessionDocFamilyToken<T, I>, key: string): Promise<void>;
  retireDoc<T extends JsonObject, I extends JsonValue>(
    token: ConversationDocFamilyToken<T, I>,
    conversationId: ConversationId,
    key: string,
  ): Promise<void>;
  retireDoc<T extends JsonObject, I extends JsonValue>(
    token: TaskDocFamilyToken<T, I>,
    taskId: TaskId,
    key: string,
  ): Promise<void>;
}
```

## `WatchHandle`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface WatchHandle<T> {
  readonly value: T;
  start(listener: (value: T, ops: readonly Op[], context: Context) => Promise<void>): void;
  stop(): Promise<WatchEnd>;
  readonly closed: Promise<WatchEnd>;
}
```

## `DocumentObserver`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface DocumentObserver {
  watchDoc<T extends JsonObject>(token: SessionDocToken<T>, context: Context): Promise<DocumentWatch<T> | undefined>;
  watchDoc<T extends JsonObject>(
    token: ConversationDocToken<T>,
    conversationId: ConversationId,
    context: Context,
  ): Promise<DocumentWatch<T> | undefined>;
  watchDoc<T extends JsonObject>(
    token: TaskDocToken<T>,
    taskId: TaskId,
    context: Context,
  ): Promise<DocumentWatch<T> | undefined>;
  watchDoc<T extends JsonObject, I extends JsonValue>(
    token: SessionDocFamilyToken<T, I>,
    key: string,
    context: Context,
  ): Promise<DocumentWatch<T> | undefined>;
  watchDoc<T extends JsonObject, I extends JsonValue>(
    token: ConversationDocFamilyToken<T, I>,
    conversationId: ConversationId,
    key: string,
    context: Context,
  ): Promise<DocumentWatch<T> | undefined>;
  watchDoc<T extends JsonObject, I extends JsonValue>(
    token: TaskDocFamilyToken<T, I>,
    taskId: TaskId,
    key: string,
    context: Context,
  ): Promise<DocumentWatch<T> | undefined>;
}
```

## `Session`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface Session extends DocumentObserver {
  commit<T>(change: (tx: Tx) => T | Promise<T>, context: Context): Promise<T>;
  close(context: Context): Promise<void>;
  readonly closed: Promise<SessionEnd>;
  subscribeCommits(listener: (publication: CommitPublication, context: Context) => void): () => void;
  subscribeClose(listener: () => void): () => void;
  snapshot<T extends JsonObject>(token: SessionDocToken<T>, context: Context): Promise<Readonly<T> | undefined>;
  snapshot<T extends JsonObject>(
    token: ConversationDocToken<T>,
    conversationId: ConversationId,
    context: Context,
  ): Promise<Readonly<T> | undefined>;
  snapshot<T extends JsonObject>(
    token: TaskDocToken<T>,
    taskId: TaskId,
    context: Context,
  ): Promise<Readonly<T> | undefined>;
  snapshot<T extends JsonObject, I extends JsonValue>(
    token: SessionDocFamilyToken<T, I>,
    key: string,
    context: Context,
  ): Promise<Readonly<T> | undefined>;
  snapshot<T extends JsonObject, I extends JsonValue>(
    token: ConversationDocFamilyToken<T, I>,
    conversationId: ConversationId,
    key: string,
    context: Context,
  ): Promise<Readonly<T> | undefined>;
  snapshot<T extends JsonObject, I extends JsonValue>(
    token: TaskDocFamilyToken<T, I>,
    taskId: TaskId,
    key: string,
    context: Context,
  ): Promise<Readonly<T> | undefined>;
  documentState<T extends JsonObject>(
    token: SessionDocToken<T>,
    context: Context,
  ): Promise<DocumentState<T> | undefined>;
  documentState<T extends JsonObject>(
    token: ConversationDocToken<T>,
    conversationId: ConversationId,
    context: Context,
  ): Promise<DocumentState<T> | undefined>;
  documentState<T extends JsonObject>(
    token: TaskDocToken<T>,
    taskId: TaskId,
    context: Context,
  ): Promise<DocumentState<T> | undefined>;
  documentState<T extends JsonObject, I extends JsonValue>(
    token: SessionDocFamilyToken<T, I>,
    key: string,
    context: Context,
  ): Promise<DocumentState<T> | undefined>;
  documentState<T extends JsonObject, I extends JsonValue>(
    token: ConversationDocFamilyToken<T, I>,
    conversationId: ConversationId,
    key: string,
    context: Context,
  ): Promise<DocumentState<T> | undefined>;
  documentState<T extends JsonObject, I extends JsonValue>(
    token: TaskDocFamilyToken<T, I>,
    taskId: TaskId,
    key: string,
    context: Context,
  ): Promise<DocumentState<T> | undefined>;
  snapshotAsOf<T extends JsonObject>(
    token: RewindableConversationDocToken<T>,
    conversationId: ConversationId,
    at: EntryId,
    context: Context,
  ): Promise<Readonly<T> | undefined>;
  snapshotAsOf<T extends JsonObject, I extends JsonValue>(
    token: RewindableConversationDocFamilyToken<T, I>,
    conversationId: ConversationId,
    key: string,
    at: EntryId,
    context: Context,
  ): Promise<Readonly<T> | undefined>;
}
```

## `Storage`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/types.ts).

```ts
export interface Storage {
  commit(writes: readonly StorageWrite[], context: Context): Promise<Seq>;
  mintId<I extends Id<string>>(): Promise<I>;
  conversation(id: ConversationId, context: Context): Promise<ConversationRecord | undefined>;
  scanConversations(
    query: ConversationQuery,
    limit: number,
    cursor: Cursor | undefined,
    context: Context,
  ): Promise<Page<ConversationRecord, Cursor>>;
  entry(id: EntryId, context: Context): Promise<{ readonly entry: EntryRecord; readonly commitSeq: Seq } | undefined>;
  entry(
    conversationId: ConversationId,
    id: EntryId,
    context: Context,
  ): Promise<{ readonly entry: EntryRecord; readonly commitSeq: Seq } | undefined>;
  findLatestHeadMarker(
    conversationId: ConversationId,
    atOrBeforeEntryId: EntryId | undefined,
    context: Context,
  ): Promise<(EntryRecord & { readonly head: EntryId }) | undefined>;
  scanEntries(
    query: EntryQuery,
    limit: number,
    cursor: Cursor | undefined,
    context: Context,
  ): Promise<Page<EntryRecord, Cursor>>;
  task(id: TaskId, context: Context): Promise<TaskRecord<JsonValue, JsonValue, JsonValue> | undefined>;
  scanTasks(
    query: TaskQuery,
    limit: number,
    cursor: Cursor | undefined,
    context: Context,
  ): Promise<Page<TaskRecord<JsonValue, JsonValue, JsonValue>, Cursor>>;
  submission(id: SubmissionId, context: Context): Promise<SubmissionRecord | undefined>;
  scanSubmissions(
    query: SubmissionQuery,
    limit: number,
    cursor: Cursor | undefined,
    context: Context,
  ): Promise<Page<SubmissionRecord, Cursor>>;
  submissionByRequest(
    conversationId: ConversationId,
    requestId: string,
    context: Context,
  ): Promise<SubmissionRecord | undefined>;
  findDocument(address: DocumentAddress, at: DocumentPoint, context: Context): Promise<DocumentRecord | undefined>;
  document(id: DocumentId, at: DocumentPoint, context: Context): Promise<StoredDocument | undefined>;
  scanDocuments(
    query: DocumentQuery,
    limit: number,
    cursor: Cursor | undefined,
    context: Context,
  ): Promise<Page<DocumentRecord, Cursor>>;
  close(context: Context): Promise<void>;
}
```

## `AgentEventStream`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/harness/events.ts).

```ts
export interface AgentEventStream {
  readonly snapshot: SnapshotEvent;
  start(listener: (events: readonly AgentEvent[], context: Context) => Promise<void>): void;
  stop(): Promise<WatchEnd>;
  readonly closed: Promise<WatchEnd>;
}
```

## `FileSystem`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export interface FileSystem {
  readonly id: string;
  cwd: string;
  absolutePath(path: string, context: Context): Promise<Result<string, FileError>>;
  joinPath(parts: string[], context: Context): Promise<Result<string, FileError>>;
  readTextFile(path: string, context: Context): Promise<Result<string, FileError>>;
  openTextLineReader(path: string, context: Context): Promise<Result<TextLineReader, FileError>>;
  readTextLines(
    path: string,
    options: { maxLines?: number } | undefined,
    context: Context,
  ): Promise<Result<string[], FileError>>;
  readBinaryFile(path: string, context: Context): Promise<Result<Uint8Array, FileError>>;
  openBinaryReader(
    path: string,
    options: { noFollow?: boolean } | undefined,
    context: Context,
  ): Promise<Result<BinaryReader, FileError>>;
  writeFile(path: string, content: string | Uint8Array, context: Context): Promise<Result<void, FileError>>;
  appendFile(path: string, content: string | Uint8Array, context: Context): Promise<Result<void, FileError>>;
  truncateFile(path: string, size: number, context: Context): Promise<Result<void, FileError>>;
  flushFile(path: string, context: Context): Promise<Result<void, FileError>>;
  renameFile(sourcePath: string, destinationPath: string, context: Context): Promise<Result<void, FileError>>;
  fileInfo(path: string, context: Context): Promise<Result<FileInfo, FileError>>;
  listDir(path: string, context: Context): Promise<Result<FileInfo[], FileError>>;
  listFiles?(
    path: string,
    options: ListFilesOptions | undefined,
    context: Context,
  ): Promise<Result<FileListing, FileError>>;
  openDirReader(path: string, context: Context): Promise<Result<DirReader, FileError>>;
  watch(
    targets: readonly WatchTarget[],
    onChange: (change: WatchChange) => void,
    context: Context,
  ): Promise<Result<FileWatcher, FileError>>;
  canonicalPath(path: string, context: Context): Promise<Result<string, FileError>>;
  exists(path: string, context: Context): Promise<Result<boolean, FileError>>;
  createDir(
    path: string,
    options: { recursive?: boolean } | undefined,
    context: Context,
  ): Promise<Result<void, FileError>>;
  remove(
    path: string,
    options: { recursive?: boolean; force?: boolean } | undefined,
    context: Context,
  ): Promise<Result<void, FileError>>;
  createTempDir(prefix: string | undefined, context: Context): Promise<Result<string, FileError>>;
  createTempFile(
    options: { prefix?: string; suffix?: string } | undefined,
    context: Context,
  ): Promise<Result<string, FileError>>;
  cleanup(context: Context): Promise<void>;
}
```

## `Shell`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export interface Shell {
  exec(
    command: string | readonly string[],
    options: ShellExecOptions | undefined,
    context: Context,
  ): Promise<Result<ShellExecResult, ExecutionError>>;
  cleanup(context: Context): Promise<void>;
}
```

## `ExecutionEnv`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export interface ExecutionEnv extends FileSystem, Shell {}
```

## `TextLineReader`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export interface TextLineReader {
  readLine(context: Context): Promise<Result<TextLine | undefined, FileError>>;
  close(context: Context): Promise<void>;
}
```

## `BinaryReader`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export interface BinaryReader {
  info(context: Context): Promise<Result<FileInfo, FileError>>;
  read(offset: number, length: number, context: Context): Promise<Result<Uint8Array, FileError>>;
  scanLines(options: { startLine: number; endLine?: number }, context: Context): Promise<Result<LineScan, FileError>>;
  close(context: Context): Promise<void>;
}
```

## `DirReader`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export interface DirReader {
  next(maxEntries: number, context: Context): Promise<Result<{ entries: FileInfo[]; done: boolean }, FileError>>;
  close(context: Context): Promise<void>;
}
```

## `FileListing`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export interface FileListing {
  entries: FileListEntry[];
  truncated: boolean;
}
```

## `FileWatcher`

[Source](https://github.com/earendil-works/pi/blob/58c0b02ce552adab76014e7ed712ab7981359aa8/packages/durable/src/env/index.ts).

```ts
export interface FileWatcher {
  readonly mode: "native" | "polling";
  close(context: Context): Promise<void>;
}
```
