# AGENTS.md

This file provides guidance for AI coding agents working in this repository.

## Project Overview

A todo management application written in Go, providing a single binary that acts
as both a gRPC server (`todo serve`) and a CLI client. The server uses GORM with
SQLite for persistence and is instrumented with OpenTelemetry. Records (items,
lists, labels) are scoped per user; authentication is pluggable via a gRPC
interceptor (dummy by default, Tailscale when `--hostname` is set). A Flutter
mobile app lives under `mobile/` and talks to the gRPC server.

### Directory Structure

- `cmd/` -- Cobra CLI commands (both server and client commands)
- `internal/` -- gRPC server implementations, interceptors, helpers
- `database/` -- GORM models and database operations
- `proto/` -- Protobuf definitions and generated Go code
- `mobile/` -- Flutter application (macOS, Android); generated Dart protobuf
  code lives in `mobile/lib/proto/`

### Current State

`ItemService` is implemented in `internal/item_server.go` (items, moves,
completion) and `internal/label_server.go` (labels, tagging) and registered in
`getGrpcServer` in `cmd/serve.go`. `todo serve` starts a working gRPC server
with OpenTelemetry instrumentation, the authentication interceptor, the
error-logging interceptor, graceful shutdown, and server reflection enabled.

`getGrpcServer(dbConn, unaryAuth, streamAuth)` chains the auth interceptor
**before** `ErrorLoggingInterceptor` so unauthenticated calls are rejected
before any handler runs. Every handler calls `userIDFromContext(ctx)` first
(returns `codes.Unauthenticated` if missing) and threads the returned `userID`
into every `database.*` call.

The noun-group commands (`list`, `get`, `create`, `update`, `delete`) are
parent commands only; leaf commands attach to them via `<noun>Cmd.AddCommand`.

## Build, Test, and Lint Commands

Task runner: [Task](https://taskfile.dev/) (`Taskfile.yml`). All commands below
can also be run directly without `task`.

```bash
task build                    # or: go build -o /dev/null ./...
go test ./...                 # run all tests
task coverage                 # or: go test --cover ./...
go test -run TestRequireSecureConnection ./cmd/            # single test
go test -run TestRequireSecureConnection/localhost ./cmd/  # single subtest
go test -v -run TestRequireSecureConnection ./cmd/         # verbose
task lint                     # golangci-lint, dart fix --dry-run, flutter analyze
task sec                      # gosec ./...
task bench                    # go test -bench=. -benchmem ./...
task install                  # go install
task proto                    # generate protobuf Go + Dart code
```

### Flutter / Dart

```bash
task coverage                 # or: go test --cover ./... ; cd mobile && flutter test --no-pub --coverage
cd mobile && flutter test test/item_service_test.dart  # single test file
dart fix --dry-run            # lint (dry run)
task mac                      # flutter build macos
task apk                      # flutter build apk
```

Shared infrastructure comes from the `flutter_helper` package
(github.com/alexhokl/flutter-helper, pinned by tag in `mobile/pubspec.yaml`):
the gRPC channel (`GrpcChannelHolder`, used by `ItemService`), the
`backend_url` setting (`BackendConfig`), the intent method channel
(`IntentChannel`), `GitCommitField`, formatting helpers, `setUpInMemoryPrefs`
for tests and the lint configuration. Fix or extend those there rather than
copying code into this app. The `mac`, `apk`, signing key and `tag` tasks are
included from `../flutter-helper/taskfiles/flutter.yml`, which needs a sibling
checkout of flutter-helper.

### Wear OS

One APK serves the phone and the watch (no product flavors, since
`default-flavor` would also apply to the macOS build). `main()` asks the
`com.alexhokl.todo/wear` channel `isWatch` (`FEATURE_WATCH`) and runs `WearApp`
(`lib/wear/`) on a watch, `TodoApp` otherwise. The watch lists the titles of
the triaged or the untriaged items (a chip switches them; the last view is
saved under `wear_view`) and creates items with a title. Items queued on the
watch show as pending at the end of the untriaged list only, and a create
switches to that view.

Tailscale has no Wear OS client and the server only listens on tsnet when
`--hostname` is set, so the watch never calls the server. It goes through the
phone over the Wearable Data Layer (Kotlin in
`mobile/android/app/src/main/kotlin/com/alexhokl/todo/`):

- List: the watch sends `MessageClient.sendRequest` on `/todo/list` (a
  `ListItemsRequest` whose view is triaged or untriaged; the relay lists any
  other view as triaged). The phone's `TodoRelayService` answers with a
  `ListItemsResponse` trimmed to id and title (`trimForWatch`), as Data Layer
  messages are limited to about 100 KB. The watch caches the last list of each
  view and shows it, with its age, when the phone cannot be reached.
- Create: the watch stores a data item at `/todo/pending/<uuid>` (a
  `CreateItemRequest`), so it works with the phone off. When it syncs, the
  phone's `PendingSyncWorker` (WorkManager, retried with backoff) creates the
  item and deletes the data item. The relay remembers created UUIDs for 30
  days (`wear_created_uuids`), so a redelivered item is not created twice.
- Both phone paths run Dart in a headless `FlutterEngine` (`DartRelay`, entry
  point `wearRelayMain` in `lib/main.dart`, logic in `WearRelay`), reusing
  `ItemService.fromSettings()`; no gRPC code is duplicated in Kotlin.

The Data Layer only connects apps with the same package name and signing key,
so install the same build on both devices. `task wear-install
WATCH=<ip>:<port>` builds and installs on a watch (`task wear` only builds).
The full steps for deploying to a Pixel Watch and testing are in `README.md`
("Deploying to a Pixel Watch for testing"); update them when the watch app's
behaviour changes.

## Configuration

Configuration is resolved by Viper in this precedence order: command-line flag,
then environment variable (`TODO_` prefix), then config file
(`$HOME/.todo.yaml`).

Client flags are persistent on the root command (`--service`, `--insecure`);
server flags belong to `serve` (`--port`, `--database`, `--hostname`,
`--ts-auth-key`, `--ts-state-dir`). A command is only required to supply
`--service` when it carries the annotation `requiresService: "true"` -- client
commands must set this, server commands must not.

OpenTelemetry is configured entirely through the standard `OTEL_*` environment
variables (`OTEL_EXPORTER_OTLP_ENDPOINT`, `OTEL_SERVICE_NAME`, and so on) and is
only initialised by `serve`.

## Authentication & User Scoping

By default the server runs with the dummy interceptor, which injects a fixed
`userID = 1` so the server is usable without Tailscale (e.g. local development).
When `--hostname` is set, the server starts an in-process Tailscale node (via
`github.com/alexhokl/privateserver` / `tsnet`) that terminates the Tailscale
connection inside the process. The node's `GetCallerIdentityFromRemoteIPAddress`
API resolves the caller's peer IP to a Tailscale identity, creates a `User` on
first sight, caches the peer-IP-to-user mapping in `TailscaleAddress`, and
injects the resolved `userID` into the context under `contextKeyUser{}`.
`--ts-auth-key` is required when `--hostname` is set; `--ts-state-dir` persists
the `tsnet` state across restarts.

Every `database.*` function takes a `userID uint` parameter and scopes queries
with `Where("user_id = ?", userID)`. `findItem` and `findLabel` are scoped the
same way, so cross-user access is reported as `ErrNotFound` rather than leaking
existence. `List`, `Label`, `Effort`, `Blocker`, and `Item` each carry a `UserID`
foreign key; `List`, `Label`, and `Effort` use per-user composite unique indexes
(`idx_list_user`, `idx_label_user`, `idx_effort_user`), so two users can each
own a label named "work". An item carries at most one effort via a nullable
`EffortID` foreign key (belongs-to), unlike labels which use a many-to-many
join table. `Blocker` is one-to-many on `Item` (has-many via `ItemID` foreign
key) and carries a denormalised `UserID` for direct scoping; its description is
free-form (no normalisation or uniqueness), so `Blocker` has no composite
unique index. `LinkedItems` is a symmetric self-referential many-to-many on
`Item` via the `item_links` join table (`joinForeignKey:ItemID;
joinReferences:LinkedItemID`): linking A to B also links B to A, stored as two
join rows so GORM's Preload reads correctly from either side. Self-links are
rejected; soft-deleted linked items are filtered out of the preload via a
`deleted_at IS NULL` clause rather than active join-row cleanup.

The Tailscale interceptor depends on `github.com/alexhokl/privateserver`, which
embeds a `tsnet.Server`. `*pserver.Server` implicitly satisfies the unexported
`callerIdentityLookup` interface; tests substitute a `fakeIdentityLookup` stub
so they do not require a live Tailscale node.

No database migration logic exists -- a fresh database is required. Existing
rows would violate the new `NOT NULL user_id` columns.

## Code Style Guidelines

### Imports

Use `goimports`-style grouping with two groups separated by a blank line:

1. Standard library (`context`, `fmt`, `log/slog`, `os`, etc.)
2. All external packages including project-internal ones, sorted alphabetically

```go
import (
    "context"
    "fmt"
    "log/slog"

    "github.com/alexhokl/todo-cli/database"
    "github.com/alexhokl/todo-cli/internal"
    "github.com/spf13/cobra"
    "google.golang.org/grpc"
)
```

### Naming Conventions

- **Files:** `snake_case.go` (e.g., `error_logging.go`, `list_items.go`)
- **Test files:** `*_internal_test.go` for white-box tests in the same package
- **Packages:** lowercase single words (`cmd`, `internal`, `database`)
- **Exported types/functions:** `PascalCase` (`ItemServer`, `AutoMigrate`)
- **Unexported types/functions:** `camelCase` (`rootOptions`, `runServe`)
- **Constants (exported):** `PascalCase` (`AppName`, `DefaultPort`)
- **Constants (unexported):** `camelCase` (`maxMessageSize`)

### Cobra CLI Command Pattern

Each command lives in its own file in `cmd/` following this structure:

1. Options struct: `<command>Options` (unexported, e.g., `serveOptions`)
2. Options variable: `<command>Opts` (package-level, e.g., `serveOpts`)
3. Command variable: `<command>Cmd` (e.g., `serveCmd`)
4. `init()` function: registers flags, binds them to Viper, adds the command to
   its parent
5. Run function: `run<Command>` (e.g., `runServe`) with signature
   `func(cmd *cobra.Command, args []string) error`

### Error Handling

**CLI commands** -- wrap with `fmt.Errorf` using `%w` (or `%v` for non-wrapping):

```go
return fmt.Errorf("failed to read file: %w", err)
```

**gRPC server handlers** -- return gRPC status errors with appropriate codes:

```go
return nil, status.Errorf(codes.NotFound, "item not found: %d", id)
return nil, status.Errorf(codes.Internal, "failed to query: %v", err)
return nil, status.Errorf(codes.InvalidArgument, "title is required")
```

**Deferred resource cleanup** -- suppress close errors with blank identifier:

```go
defer func() { _ = conn.Close() }()
```

**Non-critical calls** -- suppress with blank identifier:

```go
_ = viper.BindPFlag("port", flags.Lookup("port"))
```

### Logging

Use `log/slog` structured logging (not `log` or third-party loggers). Prefer the
`Context` variants inside the server so log records are correlated with the
active trace:

```go
slog.ErrorContext(ctx, "gRPC error", slog.String("method", info.FullMethod), slog.String("error", err.Error()))
slog.Warn("failed to create directory", slog.String("path", dir), slog.String("error", err.Error()))
slog.InfoContext(ctx, "gRPC server is serving", slog.Int("port", port))
```

### Testing

- Use standard `testing` package (no testify or other assertion libraries)
- Table-driven tests with `t.Run()` subtests
- Manual assertions with `t.Errorf()`
- Database tests use an in-memory SQLite database via `setupTestDB(t)`, which
  also seeds a `User{Username: "testuser"}` (id 1) matching the dummy
  interceptor's `uint(1)`. `testUserID = 1` is the convention across the
  `database` and `internal` test packages; per-user function calls take it as
  the `userID` argument

```go
func TestExample(t *testing.T) {
    tests := []struct {
        input    string
        expected bool
    }{
        {"value1", true},
        {"value2", false},
    }
    for _, test := range tests {
        t.Run(test.input, func(t *testing.T) {
            result := someFunc(test.input)
            if result != test.expected {
                t.Errorf("expected %v but got %v", test.expected, result)
            }
        })
    }
}
```

### Types and Structs

- Database models use GORM conventions with struct tags: `gorm:"not null;unique"`
- gRPC servers embed `Unimplemented*Server` for forward compatibility
- Pointer receivers for all methods on server structs
