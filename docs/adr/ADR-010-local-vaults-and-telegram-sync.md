# ADR-010 Local vaults and Telegram sync

Status. Accepted. Supersedes ADR-008.

Context. ADR-008 treated local storage as a demo that should not ship. On a Mac,
people want their files on their own disk and a backup they do not have to run.

Decision. A Mac vault can be local, with its main copy in a folder the user
picks. A **Sync with Telegram** switch, on by default for new vaults, keeps a
one-way encrypted backup in the user's private channel.

- `TelegramSyncEngine` compares the local vault with the `sync_parts` table. It
  uploads missing parts, posts the file list changes that point to them, and only
  then deletes the parts of permanently deleted files. The channel always holds a
  complete restore point.
- A normal sync posts only the changed items, as a `changes` field on an `ops`
  message (see `docs/DATA_FORMAT.md`). A clean install restores a synced vault
  like any other Telegram vault.
- The full list is posted first, and again after 50 change messages, after 1,000
  uploaded parts, or when one change message would pass 512 KB. Restores read
  only the newest 5,000 channel messages, so the full list must not get old.
- A row is saved before each part is sent. After an interruption, the engine
  looks for that part in the channel before sending it again.
- Before posting, the engine checks that its own newest message is still the
  newest one, which needs no download. If not, it reads the history. An
  operation, or a list it did not post, means another device changed the vault. It stops and
  asks for attention instead of hiding those changes.
- The choice lives in the vault's own database. Existing vaults stay off.
- **Keep files on this Mac** in Settings turns a Telegram-backed vault into a
  synced local one (`local_conversion.dart`). It downloads and authenticates
  every part first, recording each in `sync_parts` so a stopped download
  continues, and it refuses if Telegram's file list differs from the local one or
  uploads are unfinished. One database transaction then switches the file
  locations and leaves a marker that makes the next open use the local copy. The
  existing channel becomes the backup, so no file is uploaded again.
- Android still creates Telegram-backed vaults only.

Consequences.

- Restoring a synced vault elsewhere and changing it there stops sync on the Mac
  for good. Both copies are safe, but there is no merge.
- If the channel is deleted, or the user signs in with a different Telegram
  account, sync cannot reach its channel and keeps asking for attention.
- After **Keep files on this Mac**, other devices can still open the vault from
  Telegram, but changing it there stops sync on the Mac, as above. A second
  channel made by Resilient mode is left alone and no longer used.
- Versions of Orbit from before this change ignore `changes`. They restore a
  synced vault as it was at its last full list, so restore with a current one.
- Each sync still compares the whole local database, in the background.
- Without sync, or before the first sync finishes, the Mac holds the only copy.
  The app says so, and never claims a backup before files and history are both
  uploaded.
