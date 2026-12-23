# todo-cli

A todo management application written in Go. A single binary acts as both a gRPC
server and a CLI client. Records are scoped per user; when Tailscale
authentication is enabled, each caller sees only their own todos, lists, and
labels.

## Installation

```sh
go install github.com/alexhokl/todo-cli@latest
```

Or, from a checkout:

```sh
task install
```

## Usage

### Server

```sh
todo serve --port 8080 --database ~/.todo.db
```

### Inspecting the API with grpcurl

The server enables gRPC server reflection, so `grpcurl` needs no `-proto` or
`-import-path` flags — services, methods, and message schemas are discovered
from the running server. JSON request bodies use the proto field names in
`snake_case`; enum values are accepted by name (e.g. `"ITEM_VIEW_DONE"`),
and `google.protobuf.Timestamp` fields accept an RFC3339 string.

Against `localhost` the dummy authentication interceptor is active (userID=1),
so no auth metadata is required. Against a Tailscale-exposed server the
caller's identity is resolved automatically from the peer IP — again, no
auth metadata to pass.

**Discovery** (no request body):

```sh
grpcurl -plaintext localhost:8080 list                           # all services
grpcurl -plaintext localhost:8080 list item.ItemService           # RPCs of ItemService
grpcurl -plaintext localhost:8080 describe item.Item              # Item message fields
grpcurl -plaintext localhost:8080 describe item.MoveItemRequest  # see the anchor oneof
```

**Calling RPCs** (curated to exercise every field shape):

*Empty request:*

```sh
grpcurl -plaintext -d '{}' localhost:8080 item.ItemService/ListItems   # default (triaged active)
```

*Enum field:*

```sh
grpcurl -plaintext -d '{"view":"ITEM_VIEW_DONE"}' localhost:8080 item.ItemService/ListItems
grpcurl -plaintext -d '{"view":"ITEM_VIEW_UNTRIAGED"}' localhost:8080 item.ItemService/ListItems
```

*Repeated string (label filter):*

```sh
grpcurl -plaintext -d '{"labels":["urgent","work"]}' localhost:8080 item.ItemService/ListItems
```

*Scalar + repeated + optional string:*

```sh
grpcurl -plaintext -d '{"title":"ship release","description":"draft changelog","labels":["urgent"]}' localhost:8080 item.ItemService/CreateItem
grpcurl -plaintext -d '{"title":"release","effort":"high"}' localhost:8080 item.ItemService/CreateItem
```

*Well-known Timestamp (optional `due_date`):*

```sh
grpcurl -plaintext -d '{"title":"follow up","due_date":"2026-08-15T00:00:00Z"}' localhost:8080 item.ItemService/CreateItem
```

*Google Calendar event link (empty string clears it):*

```sh
grpcurl -plaintext -d '{"title":"team sync","calendar_event_url":"https://calendar.google.com/calendar/event?eid=abc"}' localhost:8080 item.ItemService/CreateItem
grpcurl -plaintext -d '{"id":7,"calendar_event_url":"https://calendar.app.google/abc"}' localhost:8080 item.ItemService/UpdateItemCalendarEvent
grpcurl -plaintext -d '{"id":7}' localhost:8080 item.ItemService/UpdateItemCalendarEvent  # clear
```

*GitHub issue link (`https://github.com/<owner>/<repo>/issues/<number>`; empty string clears it):*

```sh
grpcurl -plaintext -d '{"title":"fix crash","github_issue_url":"https://github.com/alexhokl/todo-cli/issues/12"}' localhost:8080 item.ItemService/CreateItem
grpcurl -plaintext -d '{"id":7,"github_issue_url":"https://github.com/alexhokl/todo-cli/issues/13"}' localhost:8080 item.ItemService/UpdateItemGithubIssue
grpcurl -plaintext -d '{"id":7}' localhost:8080 item.ItemService/UpdateItemGithubIssue  # clear
```

*Scalar id:*

```sh
grpcurl -plaintext -d '{"id":7}' localhost:8080 item.ItemService/GetItem
```

*Oneof anchor (MoveItem):*

```sh
grpcurl -plaintext -d '{"id":7,"top":true}' localhost:8080 item.ItemService/MoveItem        # triage to top
grpcurl -plaintext -d '{"id":7,"after_id":3}' localhost:8080 item.ItemService/MoveItem     # relative (anchor must be triaged)
```

*Bool:*

```sh
grpcurl -plaintext -d '{"id":7,"done":true}' localhost:8080 item.ItemService/SetItemDone
```

*Add/remove repeated:*

```sh
grpcurl -plaintext -d '{"id":7,"add":["urgent"],"remove":["later"]}' localhost:8080 item.ItemService/UpdateItemLabels
```

*Empty-returning RPC (DeleteLabel → `google.protobuf.Empty`):*

```sh
grpcurl -plaintext -d '{"name":"urgent"}' localhost:8080 item.ItemService/CreateLabel
grpcurl -plaintext -d '{"id":3}' localhost:8080 item.ItemService/DeleteLabel                # prints {}
```

*Comments:*

```sh
grpcurl -plaintext -d '{"item_id":7,"body":"drafted a reply"}' localhost:8080 item.ItemService/CreateComment
grpcurl -plaintext -d '{"item_id":7}' localhost:8080 item.ItemService/ListComments
```

**Output formatting:**

```sh
grpcurl -plaintext -d '{}' -format json localhost:8080 item.ItemService/ListItems    # JSON instead of text
grpcurl -plaintext -d '{}' -emit-defaults localhost:8080 item.ItemService/ListItems  # include default-valued fields
```

**TLS to a Tailscale-exposed server:**

Drop `-plaintext` and use the tailnet hostname; the connection is secured by
Tailscale's mTLS and the in-process `tsnet` node resolves the caller's
Tailscale identity from the peer IP.

```sh
grpcurl todo.<tailnet>.ts.net:443 list
grpcurl -d '{"id":7}' todo.<tailnet>.ts.net:443 item.ItemService/GetItem
```

### Authentication

By default the server runs without authentication, attributing all data to a
single dummy user. To require Tailscale identity, run the server with
`--hostname` and a Tailscale auth key:

```sh
todo serve --hostname todo --ts-auth-key tskey-auth-... --port 443 --database ~/.todo.db
```

The server runs an in-process Tailscale node (via `tsnet`) that terminates the
Tailscale connection inside the process. It resolves each caller's identity via
`WhoIs`, creates a `User` on first sight, and caches the peer-IP-to-user
mapping. Every todo, list, and label is scoped to the owning user; cross-user
access is reported as not found. The service is accessible at
`https://todo.<tailnet>.ts.net` once the node is approved (see the
[Tailscale Services docs](https://tailscale.com/docs/features/tailscale-services)).

### Client

Client commands are grouped by verb:

```sh
todo list --service todo.example.com:443
todo get --service todo.example.com:443
todo create --service todo.example.com:443
todo update --service todo.example.com:443
todo delete --service todo.example.com:443
```

Use `--insecure` to dial without TLS. Loopback addresses (`localhost`,
`127.0.0.1`, `[::1]`) are dialled insecurely by default.

## Configuration

Values are resolved in this order of precedence:

1. Command-line flag
2. Environment variable, prefixed with `TODO_` (e.g. `TODO_SERVICE`)
3. Config file, `$HOME/.todo.yaml` by default (override with `--config`)

| Setting        | Flag                | Environment variable  | Applies to |
| ----------     | ------------------- | --------------------  | ---------- |
| Service URI    | `--service`, `-s`   | `TODO_SERVICE`        | client     |
| Insecure       | `--insecure`, `-i`  | `TODO_INSECURE`       | client     |
| Verbose        | `--verbose`, `-v`   | `TODO_VERBOSE`        | all        |
| Config file    | `--config`          | `TODO_CONFIG`         | all        |
| Port           | `--port`, `-p`      | `TODO_PORT`           | `serve`    |
| Database       | `--database`, `-d`  | `TODO_DATABASE`       | `serve`    |
| Hostname       | `--hostname`        | `TODO_HOSTNAME`       | `serve`    |
| TS auth key    | `--ts-auth-key`     | `TODO_TS_AUTH_KEY`    | `serve`    |
| TS state dir   | `--ts-state-dir`    | `TODO_TS_STATE_DIR`   | `serve`    |

Example `$HOME/.todo.yaml`:

```yaml
service: todo.example.com:443
port: 443
database: /var/lib/todo/todo.db
hostname: todo
ts_state_dir: /home/appuser/tailscale
```

### Observability

The server is instrumented with OpenTelemetry (traces, metrics, and logs) and is
configured entirely through the standard `OTEL_*` environment variables:

```sh
export OTEL_EXPORTER_OTLP_ENDPOINT=localhost:4317
export OTEL_SERVICE_NAME=todo
todo serve
```

## Android Device Setup

### Enable Developer Options

1. On the Android device, go to `Settings` → `About phone`
2. Tap **Build number** 7 times until you see "You are now a developer!"
3. Go back to `Settings` → **Developer options**
4. Enable **USB debugging**

### Pair an Android device using Android Studio

1. On the Android device, go to `Settings` → `Developer options` → enable **Wireless debugging**
2. Tap **Pair device with pairing code** — note the IP address, port, and pairing code shown
3. In Android Studio, open the device dropdown in the toolbar and select **Pair Devices Using Wi-Fi**
4. Click **Pair using pairing code** and enter the IP address, port, and pairing code from the device
5. Once paired, the device will appear in the device list and can be selected for running/debugging

### Uninstall the app from a connected Android device using adb

To remove the existing installation (required when the signing key has changed):

```sh
adb uninstall com.alexhokl.todo
```

### Install the app on a connected Android device using adb

Build the APK with `task apk`, then ensure the device is connected via USB with
USB debugging enabled and appears in:

```sh
adb devices
```

Then install the APK:

```sh
adb install mobile/build/app/outputs/flutter-apk/app-release.apk
```

If upgrading an existing installation signed with the same key, use the `-r` flag:

```sh
adb install -r mobile/build/app/outputs/flutter-apk/app-release.apk
```

## Deploying to a Pixel Watch for testing

The same APK runs on the phone and the watch. The watch never calls the server
itself: Tailscale has no Wear OS client, so it lists and creates items through
the paired phone, which calls the server over its own Tailscale connection.
The phone therefore needs the app installed and configured too.

### Before you start

- The watch is paired with the phone in the Pixel Watch app, and the watch app
  shows it as connected.
- The Mac and the watch are on the same Wi-Fi network. The watch must be on
  Wi-Fi itself (`Settings` → `Connectivity` → `Wi-Fi`), not only connected to
  the phone over Bluetooth.
- `mobile/android/key.properties` points at the release signing key. Without
  it the release APK is signed with the debug key. Either way, the phone and
  the watch must get the **same** build: the Wearable Data Layer only connects
  apps with the same package name and signing key.

### 1. Build the APK

```sh
task apk
```

The APK is at `mobile/build/app/outputs/flutter-apk/app-release.apk`.

### 2. Install and set up the app on the phone

Install the APK on the phone as described in
[Install the app on a connected Android device using adb](#install-the-app-on-a-connected-android-device-using-adb).
If the install fails with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, the installed
copy was signed with another key: uninstall it first.

Then, on the phone:

1. Open the app once. A freshly installed app stays in the "stopped" state
   until it is launched, and in that state the phone does not start its
   background relay for the watch.
2. In `Settings`, set **Backend Service URL** to the server's Tailscale
   address, and check that the item list loads.
3. Keep Tailscale connected.

### 3. Enable developer options on the watch

1. On the watch, open `Settings` → `System` → `About` → `Versions`.
2. Tap **Build number** 7 times until the watch says you are a developer.
3. Open `Settings` → `Developer options`, then enable **ADB debugging** and
   **Wireless debugging**.

### 4. Connect adb to the watch over Wi-Fi

1. On the watch, open `Developer options` → `Wireless debugging` →
   **Pair new device**. It shows a pairing code and an `IP:port`.
2. Pair from the Mac with that address and code:

   ```sh
   adb pair <ip>:<pairing-port> <pairing-code>
   ```

3. Back on the **Wireless debugging** screen, note the `IP:port` shown there.
   It uses a different port from the pairing one. Connect to it:

   ```sh
   adb connect <ip>:<port>
   adb devices
   ```

Pairing is only needed once per Mac. The connect port changes whenever
Wireless debugging is turned off and on again or the watch restarts. If that
happens, run `adb connect` again with the new port.

### 5. Install the app on the watch

```sh
task wear-install WATCH=<ip>:<port>
```

This runs `task apk`, then `adb -s <ip>:<port> install -r` with the release
APK. Updates use the same command. The watch then lists **todo** in its app
list. To install an APK you have already built without rebuilding:

```sh
adb -s <ip>:<port> install -r mobile/build/app/outputs/flutter-apk/app-release.apk
```

### 6. Test

Run each check with the watch app open:

1. **List.** The chip under the buttons names the view shown, **Triaged** or
   **Untriaged**; tap it to switch. The triaged list matches
   `todo list items` and the untriaged one `todo list items --untriaged`
   (oldest first). Close and reopen the app: it opens on the view used last.
   Turn the crown: the list scrolls. If both views show the triaged items,
   the phone still runs a build from before the untriaged view: install the
   same build on it.
2. **Create with the phone connected.** Tap **+**, then type a title or tap
   the microphone, then tap ✓. The watch switches to **Untriaged**, where
   the item shows at the end as **Pending**. After a refresh, once the phone
   has created it, it shows as a normal row. Check that it is on the server,
   untriaged:

   ```sh
   todo list items --untriaged
   ```

3. **Create with the phone away.** Turn on airplane mode on the phone (or turn
   it off), then create an item on the watch. It shows as **Pending**, and the
   list shows **Phone unreachable** with the time it was last updated. Turn
   airplane mode off. Once the phone is back online, the item appears on
   the server exactly once. Refresh the watch: the **Pending** marker is gone.
4. **Server down.** Stop the server or disconnect Tailscale on the phone, then
   create an item. It stays **Pending**. The phone retries with backoff until
   the server is back, then the item appears once.

### Logs

```sh
# watch
adb -s <ip>:<port> logcat | grep -iE "flutter|todo"
# phone: the relay and the queued creates
adb -s <phone> logcat | grep -E "TodoRelayService|PendingSyncWorker|flutter"
```

### Troubleshooting

- **Phone unreachable, but the phone is nearby.** Check, in order:
  - The Pixel Watch app on the phone shows the watch as connected.
  - The same build (same signing key) is on both devices.
  - The phone app has been opened once since it was installed.
- **Could not refresh.** The phone answered but could not reach the server.
  Open the phone app and check that the item list loads there.
- **Items stay Pending after the phone is back.** Look for `PendingSyncWorker`
  in the phone's logcat. If the phone creates the item but cannot delete the
  queued copy on the watch, the item reaches the server once but the watch
  keeps showing it as pending. Report this, since the design then needs the
  watch to delete its own copy.
- **adb loses the watch.** The watch drops Wi-Fi debugging when its screen
  turns off for a while. Wake it, then run `adb connect` again (check the
  port on the **Wireless debugging** screen).

### Clean up

```sh
adb disconnect <ip>:<port>
# to remove the app from the watch
adb -s <ip>:<port> uninstall com.alexhokl.todo
```

On the watch, turn **Wireless debugging** off afterwards: it drains the
battery.

## Android Intents

The Android app can be opened from other apps and the launcher to capture
items quickly.

| Intent | How to use | Result |
|--------|------------|--------|
| App shortcuts | Long-press the app icon | **New item**, **Untriaged** or **Time sensitive** |
| `PROCESS_TEXT` | Select text in any app and choose **Add todo** | Create form pre-filled from the selected text |
| `SEND` (`text/plain`) | Share text or a web page to **todo** | Create form pre-filled from the shared text |
| `VIEW` deep link | Open a `todo://` link (e.g. from Tasker or an NFC tag) | See below |

### Pre-filling from text

- When the share carries a subject (browsers share a page as subject = page
  title, text = URL), the subject becomes the title and the text the
  description.
- Otherwise the first non-blank line becomes the title and the remaining lines
  the description. A title longer than 120 characters is cut at a word
  boundary and the rest moves to the description.
- A lone URL becomes the description, with its host as the title.

Nothing is saved until **Save** is tapped.

### Deep links

| Link | Opens |
|------|-------|
| `todo://item/new?title=&description=&labels=` | Create form; all parameters are optional and `labels` is comma-separated (unknown labels are created on save) |
| `todo://items?view=` | Item list in the `untriaged`, `triaged` (default), `time-sensitive` or `done` view |
| `todo://item/<id>` | Item details |

### Testing intents with adb

```sh
# deep link (quote the whole command so the device shell does not treat & as a separator)
adb shell "am start -a android.intent.action.VIEW \
  -d 'todo://item/new?title=Buy%20milk&labels=home,errand'"

# share text
adb shell am start -a android.intent.action.SEND -t text/plain \
  --es android.intent.extra.TEXT "Call\ plumber" \
  -n com.alexhokl.todo/.MainActivity
```

The shortcuts in `mobile/android/app/src/main/res/xml/shortcuts.xml` refer to
the application ID `com.alexhokl.todo` and the activity
`com.alexhokl.todo.MainActivity`; update them if either changes.

### Google AI Edge Gallery skills

[`google-ai-edge-gallery-skills/`](google-ai-edge-gallery-skills) contains
[Agent Skills](https://github.com/google-ai-edge/gallery/blob/main/skills/README.md)
for the Google AI Edge Gallery app, so an on-device model can open the create
form from a sentence or photo, or schedule a reminder that opens it.

### Agent skill

[`skills/todo-cli/`](skills/todo-cli) is an Agent Skill that teaches a coding
agent to drive the `todo` CLI (items, labels, efforts, blockers and comments).
Symlink it into the agent's skills directory, e.g.
`ln -s "$PWD/skills/todo-cli" ~/.agent/skills/todo-cli`.

## Development

```sh
task build      # build
task test       # run tests
task coverage   # run tests with coverage
task lint       # golangci-lint, dart fix --dry-run, flutter analyze
task sec        # gosec
task proto      # regenerate protobuf Go code
```

See [AGENTS.md](AGENTS.md) for architecture and code style details.
