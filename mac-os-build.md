# Orbit for macOS: plan

Status: revision 8, 2026-12-28. Based on Orbit 0.33.0 in `orbit-mac`, a fork of
[`SachinD6/orbit`](https://github.com/SachinD6/orbit).

**Goal:** a signed macOS app where people can start with a vault on their Mac,
keep it synced to Telegram automatically unless they opt out, and play their
media.

**Where it stands:** nothing has been built yet. No locked plugin should block
compilation, but Telegram and media playback need real work. Findings come from
reading the code and checking plugin versions on pub.dev. Phase 1 tests the
biggest assumptions before any larger work starts.

## Plan at a glance

| Phase | Outcome | Depends on |
| --- | --- | --- |
| 0. Setup | Tools installed, scope recorded | - |
| 1. Trial build | Local vault works on a Mac | 0 |
| 2. Mac foundations | Fast crypto, tests and CI on macOS | 1 |
| 3. Telegram | Sign-in, backup, and restore work | 1 |
| 4. Automatic sync | A local vault backs itself up to Telegram | 3 |
| 5. Media | Video and audio play | 1 |
| 6. Mac experience | Feels right with a mouse, keyboard, and windows | 1 |
| 7. Release | Signed and notarized app | 2 to 6 |

Phase 4 needs Phase 3. Otherwise, phases 2 to 6 can be reordered.

## Phase 0: Setup

- Install Flutter 3.24.5, the version CI pins, outside the repo.
- Install CocoaPods.
- Record the Mac scope in a new ADR.
  [ADR-001](docs/adr/ADR-001-flutter-android-first.md) currently puts desktop
  out of scope.
- Settle the bundle ID (see [Decisions](#decisions)). Changing it later can cut
  the app off from its stored keys and data.

**Done when:** `flutter doctor` reports no Xcode or CocoaPods problems.

## Phase 1: Trial build

Work on a new branch:

```bash
cd app
flutter create --platforms=macos --org com.goodmanvn2003 --project-name orbit .
flutter pub get
flutter build macos --debug --dart-define=ORBIT_E2E=1
```

Review the diff after `flutter create`, and drop unrelated changes outside
`macos/`. `ORBIT_E2E=1` allows a local vault without Telegram. It is a test flag,
so Phase 4 replaces it with a proper onboarding option.

Add these entitlements to both the debug and release files:

| Entitlement | Reason |
| --- | --- |
| `com.apple.security.network.client` | Telegram and update checks |
| `com.apple.security.network.server` | Local media streaming server |
| `com.apple.security.files.user-selected.read-write` | Import and export |
| `keychain-access-groups` | Secure key storage |

**Fix import before importing anything.** The fallback file picker marks every
file with `moveSource: true` in
[`library_screen.dart`](app/lib/library/library_screen.dart). That is safe on
Android, where the picker returns a temporary copy. On a Mac it returns the
user's original, which Orbit would then move or delete. Import must copy on
macOS, with a test proving the original is untouched. Until then, test only with
throwaway files.

This phase answers three questions:

1. **Does Flutter 3.24.5 build with Xcode 27.3?** If not, a newer Flutter is
   needed, which also affects Android and CI. Make that its own pull request.
2. **Which SQLite loads?** The app needs SQLCipher but could pick up Apple's
   plain SQLite. In that case [`_keySetup`](app/lib/db/database.dart) refuses to
   open the vault, so data is not stored unencrypted. The fix is a macOS loader
   override.
3. **Does Keychain access work** with local development signing?

**Done when:** the app creates a vault, imports a file without touching the
original, and opens that file again after a restart.

**Stop and rethink if:** SQLCipher or the Keychain cannot be made to work. Do
not work around either with weaker storage.

**Results so far:**

1. Yes, with the minimum macOS version raised to 12.0.
2. SQLCipher loads, with no override needed. The database is encrypted, and a
   wrong key is refused.
3. Not without a signing certificate (error -34018). Debug builds use the login
   keychain instead, and release builds still use the protected one. That still
   needs testing in a signed build with `keychain-access-groups`.

[`macos_vault_test.dart`](app/integration_test/macos_vault_test.dart) covers
import, reopening, and an untouched original inside the Mac app. Importing by
hand through the file picker is not tested yet.

## Phase 2: Mac foundations

**Results so far:**

- libsodium 1.0.22 is bundled. On an Apple silicon Mac it encrypts at about
  794 MB/s, against about 75 MB/s for the Dart cipher.
  `tool/build_libsodium_macos.sh` rebuilds it from the official release.
- Crypto, the database, and vault file access run off the UI thread in the app.
- Host tests on a Mac use SQLCipher and libsodium.
- A signed release build can use the data protection keychain.
- A macOS CI job is added. It has not run yet.
- A 1 GB file imported by hand in a few seconds. The original was unchanged and
  the saved copy matched it exactly.

**Scope:**

- **Bundle libsodium.** macOS always uses the pure Dart cipher today
  ([`block_cipher.dart`](app/lib/core_crypto/block_cipher.dart)). The repo's
  desktop benchmarks show about 17 MB/s for Dart and 257 to 298 MB/s for
  libsodium. These were not measured on a Mac. The file format is the same, so
  existing vaults are unaffected.
- **Load it by platform.** `libsodium.so` is hardcoded in both
  [`sodium_crypto.dart`](app/lib/core_crypto/sodium_crypto.dart) and
  [`hmac_sha256.dart`](app/lib/core_crypto/hmac_sha256.dart).
- **Move heavy work off the UI thread.** The
  [crypto worker](app/lib/core_crypto/crypto_worker.dart) and background
  database are only on by default for Android.
- **Run the tests on a Mac.** The
  [SQLCipher test helper](app/test/sqlcipher_host.dart) only supports Linux, so
  database tests would not use SQLCipher on a Mac.
- **Add a macOS CI job.** All current jobs run on Ubuntu.
- **Sign with a developer team.** Put `DEVELOPMENT_TEAM` and
  `CODE_SIGN_IDENTITY = Apple Development` in
  `app/macos/Runner/Configs/Signing.local.xcconfig`, which git ignores. Debug
  builds work without it. Release builds need it, because they keep the vault
  key in the data protection keychain. Tested in a signed release build: a value
  can be saved, read after a restart, and deleted.

**Done when:** `flutter analyze` and the full test suite pass on macOS with no
SQLCipher tests skipped, and large imports leave the UI responsive.

## Phase 3: Telegram

**Results so far:**

- TDLib 1.8.72 builds for Apple silicon with `tool/build_tdlib_macos.sh`, and
  starts, answers, and closes inside the app.
- The app finds it by platform and uses the background session on macOS.
- Users enter their own Telegram API credentials on the sign-in screen.
- Checked by hand: sign-in, upload, and a restore on a clean install. A 1 GB file
  came back from Telegram with an identical SHA-256.
- **Save a copy** shows progress and can be cancelled.
- Binary files over 10 MB show a notice instead of downloading for a preview.
- Still to check: moving a vault between Android and Mac. No Intel build yet.

**Scope:**

- Build TDLib for macOS at the commit pinned in
  [`TDLIB_FFI_SPIKE.md`](app/docs/TDLIB_FFI_SPIKE.md), then bundle and sign it.
- Load it by platform. `libtdjson.so` is hardcoded in
  [`tdlib_ffi.dart`](app/lib/tdlib_spike/tdlib_ffi.dart) and
  [`tdlib_isolate_transport.dart`](app/lib/telegram_gateway/tdlib_isolate_transport.dart).
- Use the background TDLib session on macOS. Only Android uses it today, when
  reopening a vault ([`main.dart`](app/lib/main.dart)).
- Supply Telegram API credentials at build time, or let users enter their own.
  Never commit them.

**Done when:** a test account can sign in, upload a file, and restore the vault
on a clean install. Also restore an Android-made vault on the Mac, and the
reverse.

## Phase 4: Automatic sync

When creating a vault, people see a **Sync with Telegram** switch that is **on by
default**. They can turn it off to keep the vault only on their Mac, and change
their mind later in Settings. With sync on, changes upload in the background and
the Mac keeps its own full copy.

**Results so far:**

- Built as described in [ADR-010](docs/adr/ADR-010-local-vaults-and-telegram-sync.md).
- Vaults that already live in Telegram get **Keep files on this Mac** in
  Settings > Backup. It downloads and checks every file, then makes the Mac copy
  the main one with sync on, without uploading the files again.
- Automated tests with a stand-in for Telegram cover every "Done when" item below.
- Still to check by hand with a real Telegram account: a first sync, quitting
  partway through, a restore on a clean install, and **Keep files on this Mac**
  (use a test vault first).
- Known limits: sync stops for good if another device changes the vault, if the
  channel is deleted, or after signing in with a different Telegram account.

### What exists today

Settings already has a one-time move to Telegram
([`telegram_migration.dart`](app/lib/vault/telegram_migration.dart)). It uploads
the encrypted files and history, keeps the same recovery phrase, and has tests.
It is not ongoing sync:

| Today | Needed |
| --- | --- |
| Switches the vault from local to Telegram storage | Keep both, with the Mac copy as the main one |
| New files go only to Telegram afterwards | Save on the Mac first, then upload |
| Blocks the app behind a progress window | Run in the background |
| A failed attempt starts over with a new channel | Resume in the same channel without duplicates |

### Scope

The first version is a **one-way backup from one Mac to Telegram**. Editing the
same vault on several devices is separate, later work: the app has no ongoing
download of changes from other devices, and `STATUS.md` lists live multi-device
use as unproven.

### How it should work

First, add "Create a vault on this Mac" to onboarding in normal builds, with the
sync switch on that screen. Then:

1. **Connect Telegram.** With the switch on, sign-in is the next step. Create one
   private channel, and save its ID straight away so a retry reuses it. If the
   user skips sign-in or it fails, still create the vault and show "Telegram not
   connected" with a button to finish. Nothing uploads until they sign in.
2. **Track each upload.** A file part currently has room for only one storage
   location. Add a local table that records each part's Telegram copy and its
   state: waiting, uploaded, or failed.
3. **Upload files before history.** Send the encrypted parts first, then the
   change history that points to them. The uploaded history must contain
   Telegram locations, not local ones. This keeps every restore point complete.
4. **Keep going.** Upload new changes automatically. Continue after a restart,
   lost connection, or Telegram rate limit, and follow the existing Wi-Fi and
   charging rules.
5. **Copy deletions carefully.** Moving a file to Trash syncs as a change.
   Telegram copies are removed only when the file is permanently deleted.
6. **Show the state.** Settings shows "Off", "Telegram not connected", "Up to
   date", "Syncing", "Waiting", or "Needs attention", with the last successful
   sync time.

People can also pause sync or turn it off. Turning it off keeps the Mac copy and
asks whether to keep or delete the Telegram copy.

### Safeguards

- The switch is always visible before the vault is created, with a short note on
  what gets uploaded and where. Sync never starts without a Telegram sign-in.
- The default applies only to new vaults. Existing local vaults stay local until
  the user turns sync on.
- The choice is remembered. Updates and restarts never turn sync back on.
- Only encrypted data is uploaded, as today.
- A Telegram failure never blocks using the vault on the Mac.
- The app never says "backed up" until the files and history are both uploaded.
- Until the first sync finishes, the app warns that losing the Mac means losing the files,
  and that the recovery phrase alone cannot bring them back.

### Constraints

- The tracking table changes the local database, so it needs a schema version
  bump, a migration, and migration tests. The Telegram format gains one optional
  field for changes, which older versions ignore.
- It needs a new ADR that replaces
  [ADR-008](docs/adr/ADR-008-local-demo-gateway.md), which describes local
  storage as a demo that should not ship.
- Account limits still apply. See
  [Telegram constraints](docs/TELEGRAM_CONSTRAINTS.md) and
  [ADR-005](docs/adr/ADR-005-telegram-terms-risk.md).
- New text is needed in English, Spanish, Vietnamese, Simplified and Traditional Chinese, and Japanese.

**Done when:**

- a new vault has sync on by default, and opting out uploads nothing
- an existing local vault, once sync is turned on, syncs fully, and later changes upload on their own
- quitting or going offline partway through causes no lost or duplicate files
- the vault still opens and works offline
- a clean install restores everything using the recovery phrase and Telegram

## Phase 5: Media

**Results so far:**

- AVPlayer plays, seeks, and resumes straight from the encrypted vault. It reads
  through Orbit's own loader, so macOS keeps no web cache of the media.
- Sound tracks, subtitles, playback speed, full screen, and sideways phone videos
  work. Playback continues when another app is in front.
- Videos, album art, and images get real thumbnails.
- Checked with real files: MP4, M4V, MOV (HEVC), MP3, M4A, AAC, FLAC, WAV, and
  3GP. A 1.5 GB video used under 100 MB of memory.
- [`macos_media_test.dart`](app/integration_test/macos_media_test.dart) plays a
  clip inside the Mac app, checks the picture, and searches the app's files for
  decrypted media.
- **Not supported by AVPlayer:** MKV, WebM, FLV, WMV, and OGV. They show "This Mac
  cannot play this file" and can still be saved as a copy. Playing them needs a
  bundled player such as libmpv.
- Picture in Picture is left out for now.
- Checked by hand in the app with a generated test video.
- Still to check by hand: album art from a real song, and playback from a vault
  whose files are only in Telegram.

**Scope:**

- **Playback:** [`OrbitMedia3Player`](app/lib/viewer/orbit_player.dart) does
  nothing outside Android. Prototype AVPlayer against the local streaming server
  first. A cross-platform player is the fallback if format or subtitle support
  falls short.
- **Thumbnails:** native media extraction is Android-only. AVFoundation can
  replace it.

**Done when:** common video and audio files play, seek, and resume from an
encrypted vault without writing decrypted copies to disk.

## Phase 6: Mac experience

The goal is an app that works like a Mac app and still looks like Orbit. It keeps
the colors, font, icons, and light and dark themes from the
[design system](docs/DESIGN_SYSTEM.md). Layout and controls change on macOS only.

### What changes

| Today on a wide window | On the Mac |
| --- | --- |
| Navigation rail plus a separate Library sidebar | One sidebar |
| Content capped at 960 points wide | Content fills the window |
| Search opens its own screen | Search field in the toolbar |
| Actions in the Library header and menus | Toolbar, right-click menus, and menu bar |
| Details open over the content | Optional details panel on the right |
| Long-press to select | Click, Shift-click, and Command-click |
| Large touch rows | Compact rows, 32 points high |

### Main window

```text
+--------------+-----------------------------------+-------------+
| Sidebar      | < >  Trip photos   [grid|list]  + | Details     |
|              |                     [ Search    ] |             |
| Library      +-----------------------------------+ Preview     |
|  Home        |                                   | Name        |
|  Recent      |  Files as a grid or list          | Size, dates |
|  Favorites   |                                   | Location    |
| Categories   |                                   | Sync state  |
|  Images ...  |                                   |             |
| Folders      |                                   | Open        |
|  ...         |                                   | Export      |
| Trash        |                                   |             |
|--------------|                                   |             |
| Sync status  |                                   |             |
+--------------+-----------------------------------+-------------+
```

- **Sidebar:** 220 points wide, resizable, and can be hidden. Settings moves to
  its own window, opened with Command-comma.
- **Toolbar:** back and forward, the current location, grid or list, sort, add,
  and search. It sits in the title bar beside the standard window buttons.
- **Grid view:** thumbnails with names, best for photos and videos.
- **List view:** sortable columns for name, date, size, and kind.
- **Details panel:** hidden until asked for with Command-I.
- **Sync status:** always at the bottom of the sidebar. It uses the Phase 4
  states, and clicking it opens transfers.

### Window sizes

| Width | Layout |
| --- | --- |
| 1100 and up | Sidebar, files, and optional details panel |
| 800 to 1099 | Sidebar and files. Details open over the files. |
| 640 to 799 | Files only. The sidebar opens from a toolbar button. |

The default window is 1280 by 800, which fits the sidebar, five columns of files,
and the details panel. On a smaller screen it shrinks to fit. The smallest size
is 640 by 480. The app remembers its size and position.

### Mouse and keyboard

| Action | Input |
| --- | --- |
| Open | Double-click or Command-Down |
| Quick preview | Space |
| Select several | Shift-click, Command-click, or drag a box |
| Rename | Return |
| Move to Trash | Command-Delete |
| Import | Command-O, or drag in from Finder |
| New folder | Shift-Command-N |
| Search | Command-F |
| Lock the vault | Control-Command-L |
| Select all | Command-A |
| Copy, then paste | Command-C, Command-V |
| Move copied items here | Option-Command-V |
| Duplicate | Command-D |
| Undo | Command-Z |
| Export | Command-E |
| More actions | Right-click |

Every action is also in the menu bar, so shortcuts are easy to find. Dropping
files on a folder imports them there, and dragging inside the app moves them.
Dragging out to Finder creates a decrypted copy, so leave it out of the first
version and use Export instead.

### File management

Files and folders behave the same way everywhere: in folders, categories, Recent,
Favorites, and search results.

| Area | Today | On the Mac |
| --- | --- | --- |
| Select | A selection mode with a toolbar | Standard Mac selection, with no mode |
| Move | Folder picker, or drag one item by its handle | Also drag or paste any number of items |
| Copy | Folder picker. Name clashes get "(2)". | Also paste, duplicate, or Option-drag |
| Rename | Dialog, with prefix, suffix, and numbering for several | Edit in place, plus a preview for several |
| Delete | Confirm, move to Trash, undo from a message | Straight to Trash, then restore or delete permanently from there |
| Import | Files only | Files and whole folders |
| Export | One file, or the whole vault | Any selection, including folders |
| Search | Up to 200 results, filtered afterwards | Filters applied to the whole vault |

#### Selecting

- Files and folders can be selected together. Shift extends the range, and
  Command adds or removes one item.
- Select all includes items that have not scrolled into view yet.
- The selection survives sorting and switching between grid and list. It clears
  when the location changes.
- With several items selected, the details panel shows the count and total size.
- If a folder and something inside it are both selected, as can happen in search,
  act on the folder only.

#### Moving and copying

- Dragging moves, and holding Option copies. Hovering over a folder opens it.
- Copy and paste stays inside Orbit. Nothing from the vault goes on the clipboard,
  not even file names. Pasting files copied in Finder imports them.
- A folder cannot go inside itself, as today.
- **Name clashes:** ask whether to keep both, replace, or skip, with "Apply to
  all". Folders can also be merged. Replaced items go to Trash, never straight to
  permanent deletion.
- A move or copy inside the vault either finishes completely or changes nothing,
  as today.
- Copies share stored data with the original. Deleting one permanently must never
  remove data another copy still needs, on the Mac or in Telegram.

#### Renaming

- Press Return to edit in place. The name is selected without its extension, and
  changing the extension asks first.
- For several items, choose find and replace, add text, or number them. Show old
  and new names before applying.
- Renaming does not check for duplicate names today. Add the check in
  `VaultService`, so that it covers single and batch renames.

#### Deleting and Trash

Deleting always moves items to Trash first. From there, the user decides whether
to restore them or delete them permanently. **Orbit never empties Trash or
permanently deletes files on its own.**

**Moving to Trash**

- Command-Delete, right-click, and the menu bar all move items to Trash.
- There is no confirmation, because the action can be undone. A message offers
  Undo, and Command-Z works too.
- No command outside Trash deletes permanently.

**In Trash**

| Action | What it does | Asks first? |
| --- | --- | --- |
| Restore | Puts the selected items back where they were | No |
| Delete permanently | Removes the selected items for good | Yes |
| Empty Trash | Removes everything in Trash for good | Yes |

- Open Trash from the sidebar, which shows how many items it holds.
- Each item shows its name, original location, deletion date, and size. The top
  of the screen shows the total space Trash is using.
- Items can be sorted, searched, previewed, and selected in groups. Trashed
  folders can be opened to restore or delete single items inside them.
- Normal search leaves out trashed items.

**Restoring**

- If the name is taken, keep both by adding "(2)", as today.
- If the original folder is also in Trash, offer to restore that folder too or
  choose another place. If the folder no longer exists, ask where to put the item.

**Deleting permanently**

- The confirmation states the number of items and total size, and says it cannot
  be undone. Cancel has focus.
- With sync on, it also says the Telegram copy will be deleted. If the Mac is
  offline, remove the local copy now and the Telegram copy at the next sync.
- Data still used by another copy of the file is kept, as today.

**While in Trash,** items still take up space on the Mac, and in Telegram if
synced. If the disk is nearly full, suggest reviewing Trash, but never empty it
automatically.

Restore, permanent delete, and Empty Trash already exist. The new parts are the
item count, sizes, location, search, preview, opening trashed folders, and
choosing where to restore. [ADR-007](docs/adr/ADR-007-trash-and-export.md)
proposes a 30-day grace period and a cleanup job. The code has no timed cleanup,
so update the ADR to say that only the user empties Trash.

#### Undo

Command-Z covers move, copy, rename, delete to Trash, and new folder. The Edit
menu names the action, such as "Undo Move". The history is cleared when the vault
locks. Import, export, and permanent deletion cannot be undone.

#### Importing

- Pick files or folders, drag them in, or paste them from Finder.
- **Always copy. Never move or delete the original.**
- Keep the folder structure. Skip system files such as `.DS_Store`, and do not
  follow symbolic links.
- Before a large import, show the number of files, total size, and anything over
  the 4 GiB limit. Check that there is enough free disk space.
- Show one progress entry per import, with pause and cancel. One bad file does
  not stop the rest, and a summary lists any that failed.
- Point out files already in the vault, and offer to skip them.

#### Exporting

- Export any mix of files and folders, keeping the folder structure.
- Say clearly that exported files are not encrypted.
- Never silently overwrite. Exporting the whole vault can replace existing files
  today, so give it the same name-clash choices.
- Show progress and allow cancel. Remove any partly written file on cancel, and
  list failures at the end.
- With sync on, export from the Mac copy, so it works offline.

#### Searching

Search covers names, tags, and recognized text today, but it has gaps:

- It returns at most 200 results, then applies the filters and folder scope to
  those. Matches beyond the first 200 never appear.
- Name search only matches from the start of a word, and words must be in order.
  "photos trip" does not find "trip photos".

The new version should:

- Apply filters, folder scope, and sorting in the database, and load more results
  while scrolling.
- Match words in any order, and parts of words from three characters up.
- Filter by kind, date range, size range, tag, and favorite, shown as removable
  chips.
- Search the whole vault by default, with a "This folder" switch.
- Show each result's location, and why it matched when the name does not.
- Support every file action from the results, plus "Show in folder".

Finding parts of words needs a new search index. That means a database migration,
and a check of its size and speed with 200,000 files. Search text stays inside
the encrypted database.

#### Testing

- Mixed selections of files, folders, and nested items
- Every name-clash choice, including "Apply to all"
- 10,000 items moved, copied, and deleted at once
- Quitting or losing disk space partway through an import and an export
- Original files unchanged after every kind of import
- Trashed items still there after a restart, an update, and a long time
- Restoring when the name is taken, or the folder is trashed or gone

### Other screens

- **Onboarding:** a centered panel with one step at a time: create or restore,
  the **Sync with Telegram** switch (on by default), Telegram sign-in, then the
  recovery phrase.
- **Viewer:** fills the main window with the existing dark controls. Arrow keys
  move between files and Escape closes it.
- **Dialogs:** centered. The safe choice has focus, so pressing Return never
  deletes anything.
- **Lock screen:** hides all file names and thumbnails. App lock depends on Touch
  ID or password support, which Orbit does not have on macOS yet.

### Build order

1. Sidebar, toolbar, and window sizes (built; Settings stays in the sidebar until
   its window exists)
2. Selection, right-click menus, shortcuts, and menu bar (built; Space comes with
   part 6)
3. Move, copy, rename, delete, and undo (undo, copy and paste, duplicate, and
   dragging are built; name clashes, renaming in place, and the new Trash are next)
4. Folder import, drag-in from Finder, and export of any selection
5. List view and search
6. Details panel and quick preview
7. Settings window and onboarding

### Rules

- Keep Android's layout, widget keys, and accessibility labels unchanged.
- Moving to Trash skips the confirmation on macOS only. Record this exception to
  the rule in [`AGENTS.md`](AGENTS.md) that destructive actions confirm first.
- Compact controls are for macOS only. The design system's 48-point touch target
  still applies on Android, so record the exception there.
- Check light and dark themes, reduced motion, VoiceOver, 200 percent text, and
  using the app with only a keyboard.
- New text is needed in English, Spanish, Vietnamese, Simplified and Traditional Chinese, and Japanese.

Optional later work: Touch ID for app lock, Apple's Vision framework for OCR, and
sharing to other apps.

**Done when:** importing, finding, viewing, organizing, and exporting files all
work with just a keyboard, and with just a mouse, at every window size above.

## Phase 7: Release

- **Updates:** the updater only handles Android APKs and checks upstream
  releases. Without its Android bridge, background checks do nothing and manual
  checks show an error. Hide it for the first release.
- **Links:** point the source link in
  [Settings](app/lib/settings/settings_screen.dart) at this fork.
- **Distribution:** sign with a Developer ID, notarize, and package the app.
  This needs a paid Apple Developer account.
- **Docs:** add Mac install steps and release notes.

**Done when:** the app opens without security warnings on a Mac that has never
run it.

## Decisions

| Decision | Recommendation | Needed by |
| --- | --- | --- |
| Bundle ID | `com.goodmanvn2003.orbit`, not the upstream developer's ID | Phase 1 |
| Keep Android code? | Yes. Removing it makes upstream fixes harder to merge. | Phase 1 |
| Allow local-only vaults? | **Decided: yes**, by turning sync off. | - |
| Where are vault files kept? | **Decided:** Orbit asks when a vault is created or restored. Only encrypted data goes there. The key, thumbnails, and temporary files do not. | - |
| Deleting files | **Decided:** always to Trash. Only the user deletes permanently, with no automatic cleanup. | - |
| Automatic sync default | **Decided: on** for new vaults, and the user can turn it off. | - |
| Two-way sync between devices? | Not in the first version. | After Phase 4 |
| Mac App Store? | Not at first. Ship a notarized download. | Phase 7 |
| App name | Ask upstream before shipping publicly as "Orbit". | Phase 7 |

## Rules for this work

- Never move, change, or delete a user's original files.
- Existing vaults must stay readable. The encrypted storage format does not
  change. Sync and search add to the local database, with migrations.
- Keep Mac code behind platform checks, so Android behavior does not change.
- Use one pull request per piece of work, with checks passing.

## Plugin support

| Plugin | Version | macOS |
| --- | --- | --- |
| `battery_plus` | 6.2.3 | Yes |
| `connectivity_plus` | 6.1.5 | Yes |
| `file_picker` | 8.3.7 | Yes |
| `flutter_secure_storage_macos` | 3.1.3 | Yes |
| `path_provider_foundation` | 2.4.1 | Yes |
| `pdfrx` | 1.0.101 | Yes |
| `sqlcipher_flutter_libs` | 0.6.8 | Yes |
| `flutter_foreground_task` | 8.17.0 | No. Call failures are caught. |
| `google_mlkit_text_recognition` | 0.14.0 | No. Only used on Android. |
