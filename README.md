# Offline-First Notes App

A production-ready offline-first notes application for iOS 17+ built with SwiftUI, SwiftData, and async/await concurrency.

## Architecture

### Repository Pattern with Protocol Abstraction

```
SwiftUI Views
    ↓
NotesViewModel (@MainActor)
    ↓
NoteRepository (Actor) ← Protocol
    ↓
├── LocalDataSource (SwiftData)
├── RemoteDataSource (Mock API)
└── NetworkMonitor
```

## Core Features

- Create, Edit, Delete notes
- Real-time search across title and content
- Sort by date or title
- Pull-to-refresh sync
- Per-note visual sync state indicators
- Retry failed uploads
- Cancel ongoing uploads
- Automatic sync on network restoration

## Sync State Machine

### State Transitions

1. **Successful Upload Flow**
   - `pendingUpload` → `uploading` → `uploaded` → `synced`

2. **Offline Creation**
   - `pendingUpload` → `waitingForNetwork`

3. **Upload Failure**
   - `uploading` → `failed`

4. **Manual Cancellation**
   - `uploading` → `cancelled`

5. **Delete Flow**
   - `pendingDelete` → `deleting` → removed locally

### State Rules

- Upload never starts if network is unreachable
- Notes created offline remain in `waitingForNetwork`
- Network restoration automatically triggers sync
- Failed uploads can be retried manually
- Ongoing uploads can be cancelled

## Network Awareness

The `NetworkMonitor` uses `NWPathMonitor` to track connectivity:
- Real-time network status updates
- Automatic sync trigger on reconnection
- Visual online/offline indicator

## Concurrency

- All async operations use `async/await`
- `TaskGroup` for parallel syncing
- Task cancellation support
- `@MainActor` for UI updates
- Actor isolation for data sources and repository

## File Structure

```
FirstNoteApp/
├── Models/
│   ├── Note.swift              # SwiftData model
│   └── NoteDTO.swift           # Data transfer object
├── Views/
│   ├── NotesListView.swift     # Main list with search/sort
│   ├── NoteRowView.swift       # Row with sync indicator
│   ├── NoteDetailView.swift    # Note detail screen
│   └── NoteEditorView.swift    # Create/edit form
├── ViewModels/
│   └── NotesViewModel.swift    # Main view model
├── Repository/
│   └── NoteRepository.swift    # Business logic layer
├── DataSources/
│   ├── LocalDataSource.swift   # SwiftData operations
│   └── RemoteDataSource.swift  # API operations
├── Network/
│   ├── NetworkMonitor.swift    # Connectivity tracking
│   └── MockAPIService.swift    # Mock backend
└── FirstNoteAppApp.swift       # App entry point

FirstNoteAppTests/
├── NoteRepositoryTests.swift       # Repository logic tests
├── SyncStateMachineTests.swift     # State transition tests
└── NotesViewModelTests.swift       # ViewModel tests
```

## Testing

Unit tests are located in `FirstNoteAppTests/FirstNoteAppTests.swift` and validate all mandatory requirements:

### Test Cases (11 tests)

✅ **testOfflineCreationKeepsNoteInWaitingForNetwork**
- Validates that notes created offline remain in `waitingForNetwork` state
- Ensures no upload attempts when offline

✅ **testNetworkRestorationAutoTriggersSync**
- Confirms automatic sync when network connectivity is restored
- Tests transition from `waitingForNetwork` to uploaded states

✅ **testSuccessfulUploadFlow**
- Tests complete upload flow: `pendingUpload` → `uploading` → `uploaded` → `synced`
- Validates state transitions during successful sync

✅ **testUploadFailureFlow**
- Tests failure handling when remote API fails
- Validates transition to `failed` state

✅ **testRetryLogic**
- Tests manual retry of failed uploads
- Validates recovery from failed state to successful upload

✅ **testCancellationStateHandling**
- Tests manual cancellation of ongoing uploads
- Validates transition to `cancelled` state

✅ **testDeleteSyncFlow**
- Tests delete synchronization with remote
- Validates local and remote deletion

✅ **testConflictResolution**
- Tests timestamp-based conflict resolution
- Validates `remoteUpdatedAt` is set after sync

✅ **testSuccessfulUploadStateTransition**
- Validates state machine transitions during upload
- Tests `pendingUpload` → `synced` flow

✅ **testUploadNeverStartsWhenOffline**
- Ensures uploads never start without network
- Validates offline state handling

### Running Tests

Run tests in Xcode:
```bash
# Command line
xcodebuild test -project FirstNoteApp.xcodeproj -scheme FirstNoteApp -destination 'platform=iOS Simulator,name=iPhone 16'

# Or in Xcode: Cmd+U
```

### Mock Implementations

Tests use mock implementations for isolation:
- `MockLocalDataSource`: In-memory SwiftData simulation
- `MockRemoteDataSource`: Configurable API with delays and failures
- Uses real `NetworkMonitor` with controllable `isConnected` property

Run tests: `Cmd+U` in Xcode

## Technical Constraints Met

- ✅ iOS 17+
- ✅ SwiftUI with NavigationStack
- ✅ SwiftData for persistence
- ✅ async/await only (no callbacks/combine)
- ✅ Repository pattern with protocols
- ✅ Mock API (no third-party libraries)
- ✅ No external dependencies

## Usage

1. Launch app
2. Create notes (works offline)
3. Notes sync automatically when online
4. Pull to refresh for manual sync
5. Tap sync indicator to retry failed uploads
6. Tap X during upload to cancel

## Sync Indicators

- 🟢 Green checkmark: Synced
- 🔵 Blue arrow: Pending/Uploading
- 🟠 Orange wifi slash: Waiting for network
- 🔴 Red triangle: Failed (tap to retry)
- ⚪ Gray X: Cancelled
- ⏳ Spinner: Upload in progress (tap X to cancel)
