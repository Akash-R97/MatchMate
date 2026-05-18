# MatchMate

MatchMate is an iOS app built with SwiftUI. It shows matrimonial-style match cards using profile data from the JSONPlaceholder users API. You can accept or decline matches with buttons or swipe gestures. Your choices are saved on the device and synced in the background when the network is available.

## What the app does

- Loads match profiles in pages as you scroll (infinite scrolling until the API has no more data)
- Shows profile image, name, location, company, email, and Accept / Decline buttons
- Supports Tinder-style swipe gestures on pending cards (see below)
- Updates the card to **Match Accepted** or **Match Declined** after a decision
- Filters matches by status (All, Pending, Accepted, Declined) and supports search by name, city, or company
- Works offline using cached profiles stored in Core Data
- Syncs decisions to the server in the background when connectivity is available (no sync status shown in the UI)
- Handles loading, empty, filtered-empty, offline, and error states in the UI

JSONPlaceholder does not provide real profile photos. The app uses generated avatar URLs and falls back to initials when an image cannot be loaded.

## Swipe gestures

Pending match cards support horizontal swipe gestures, similar to Tinder:

| Action | Gesture |
|--------|---------|
| Accept | Swipe right |
| Decline | Swipe left |

While swiping, the card tilts and shows a green **ACCEPT** or red **DECLINE** overlay. If you release past the threshold, the card animates off screen and the decision is saved. If you release early, the card springs back.

Notes:

- Swipe only works on cards that do not have a decision yet.
- Accept and Decline buttons remain available on every pending card.
- Swipe horizontally on the card body. Vertical drags scroll the list.
- Decisions from swipes use the same persistence and background sync as button taps.

Implementation: `MatchMate/Views/SwipeableMatchCardModifier.swift`, applied from `MatchCardView.swift`.

## Tech stack

- SwiftUI
- Core Data
- URLSession
- Network (`NWPathMonitor`)
- Combine
- XCTest

No third-party dependencies are required.

## Project structure

The app uses MVVM with clear separation of concerns:

- **Views** — SwiftUI screens, match cards, and swipe handling
- **ViewModels** — UI state, filtering, and pagination
- **Repository** — Coordinates API, local storage, and sync
- **Services** — Network monitoring and decision sync
- **Networking** — API client, response validation, and request logging

Protocol-based abstractions are used for the repository and network services to keep the code testable.

## API endpoints

User profiles (paginated):

```text
GET https://jsonplaceholder.typicode.com/users?_page=1&_limit=5
```

Decision sync (test endpoint):

```text
POST https://jsonplaceholder.typicode.com/posts
```

Pagination uses `_page` and `_limit`. The API returns a `Link` header to indicate whether more pages are available. JSONPlaceholder currently exposes 10 users in total, so you will see two pages when using the default page size of 5.

In Debug builds, API requests and responses are printed to the Xcode console for easier inspection.

## Running the app

1. Open `MatchMate.xcodeproj` in Xcode.
2. Select the **MatchMate** scheme.
3. Choose an iOS simulator (for example, iPhone 16 Pro).
4. Press Run.

If you see a linker error such as `Command Ld failed with a nonzero exit code`, use **Product > Clean Build Folder** and run again on a simulator.

To run on a physical device, set your Apple development team under **Signing & Capabilities**.

## Offline behavior

Profiles fetched from the API are stored in Core Data. If you go offline, cached profiles remain visible and you can still accept or decline matches using buttons or swipes. Those decisions are saved locally. When the device is back online, they are sent to the API automatically without any sync message shown to the user.

Pull down on the match list to reload from the API. That resets pagination and loads the first page again.

## Running tests

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  test \
  -project MatchMate.xcodeproj \
  -scheme MatchMate \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```

Tests cover API decoding, pagination helpers, profile filtering, persistence, and view model behavior.

## Assignment requirements

| Requirement | Implementation |
|-------------|----------------|
| API integration | Paginated `URLSession` fetch from JSONPlaceholder users |
| Card design | SwiftUI cards with image, details, Accept and Decline |
| Accept / Decline | Match Accepted / Match Declined status, buttons, and swipe gestures |
| Listing | SwiftUI `List` with search and filters |
| Local database | Core Data for profiles and decisions |
| Offline mode | Cached data and local decisions without network |
| Sync on reconnect | Pending decisions posted when online (silent, no sync UI) |
| Design pattern | MVVM with repository and service layers |
| Frameworks | SwiftUI, URLSession, Core Data, Combine, Network |
| Error handling | Loading, empty, offline, and error UI states |
