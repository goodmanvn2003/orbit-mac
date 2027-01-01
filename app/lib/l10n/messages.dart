import 'gen/app_localizations.dart';

/// Translates the English message carried by an error into [l10n]'s language.
///
/// Errors are raised in services that have no locale, so they carry English
/// text and are translated where they are shown. Unknown text, such as a raw
/// Telegram error, is returned unchanged.
String localizeMessage(AppLocalizations l10n, String message) {
  if (l10n.localeName == 'en') return message;
  final fixed = _fixed[message];
  if (fixed != null) return fixed(l10n);
  for (final (pattern, build) in _patterns) {
    final match = pattern.firstMatch(message);
    if (match != null) return build(l10n, match);
  }
  // "file name: reason", as reported for each file in an archive.
  final split = message.lastIndexOf(': ');
  if (split > 0) {
    final reason = message.substring(split + 2);
    final translated = localizeMessage(l10n, reason);
    if (translated != reason) {
      return '${message.substring(0, split)}: $translated';
    }
  }
  return message;
}

final Map<String, String Function(AppLocalizations)> _fixed = {
  // Vault and transfers.
  'A folder cannot be placed inside itself.': (l) => l.errorFolderInsideItself,
  'That name is already used in this folder.': (l) => l.errorNameTaken,
  'There is not enough free space.': (l) => l.errorDiskFull,
  'These items have changed since then, so nothing was changed.': (l) =>
      l.errorPlacesChanged,
  'This folder has items in it now, so it was kept.': (l) =>
      l.errorFolderNotEmpty,
  'Bundle member has no source file.': (l) => l.errorGeneric,
  'Choose a live folder as the destination.': (l) => l.errorChooseLiveFolder,
  'Choose an export folder outside the Orbit app data.': (l) =>
      l.errorExportInsideApp,
  'Enter a name.': (l) => l.errorEnterName,
  'Invalid bundle member size.': (l) => l.errorGeneric,
  'Invalid staged file reference.': (l) => l.errorGeneric,
  'Invalid staged upload identifier.': (l) => l.errorGeneric,
  'Missing encryption key for staged bundle member.': (l) => l.errorGeneric,
  'Only trashed items can be purged.': (l) => l.errorOnlyTrashPurged,
  'Staged local file is unavailable.': (l) => l.errorStagedFileMissing,
  'Staged upload file is missing.': (l) => l.errorStagedFileMissing,
  'That destination folder no longer exists.': (l) => l.errorDestinationGone,
  'That file changed while it was being added.': (l) => l.errorFileChanged,
  'That file could not be opened.': (l) => l.openFileFailed,
  'That file no longer exists.': (l) => l.errorFileGone,
  'That file size could not be read.': (l) => l.libraryCouldNotReadFile,
  'That item no longer exists.': (l) => l.errorItemGone,
  'This file has no stored content.': (l) => l.errorNoStoredContent,
  'This file type cannot be played.': (l) => l.errorTypeNotPlayable,
  'Transfer failed.': (l) => l.transferFailed,
  'A completed job cannot be cancelled.': (l) => l.transfersActionUnavailable,
  'Native document staging is unavailable.': (l) => l.libraryCouldNotReadFile,
  'Only a failed job can be retried.': (l) => l.transfersActionUnavailable,
  'Only a paused job can be resumed.': (l) => l.transfersActionUnavailable,
  'Only a queued job can be prioritized.': (l) => l.transfersActionUnavailable,
  'Only an active job can be paused.': (l) => l.transfersActionUnavailable,
  // Sharing.
  'No app can handle this file.': (l) => l.openFileNoApp,
  'Sharing is not available right now.': (l) => l.shareUnavailable,
  'That file is not available to share.': (l) => l.shareFileFailed,
  'Those files could not be shared.': (l) => l.shareFilesFailed,
  // Archives.
  'A selected item no longer exists.': (l) => l.errorCompressItemGone,
  'Archive contains an invalid entry size.': (l) => l.errorZipInvalid,
  'Encrypted ZIP archives are not supported.': (l) => l.errorZipEncrypted,
  'Select at least one item to compress.': (l) => l.errorCompressNothing,
  'Symbolic link entries are not supported.': (l) => l.errorZipSymlink,
  'That item is not a ZIP archive.': (l) => l.errorZipInvalid,
  // Playback.
  'No further details.': (l) => l.mediaNoFurtherDetails,
  'Playback failed.': (l) => l.mediaPlaybackFailed,
  'Playback request failed.': (l) => l.mediaPlaybackFailed,
  // Updates.
  'Could not verify the update.': (l) => l.updateErrorVerify,
  "Couldn't check for updates.": (l) => l.updateCheckFailed,
  "Couldn't download the update.": (l) => l.updateErrorDownload,
  "Couldn't start the installer.": (l) => l.updateErrorInstaller,
  'The downloaded update is no longer available.': (l) => l.updateErrorFileGone,
  'The update file did not match its checksum.': (l) => l.updateErrorVerify,
  'The update file size did not match.': (l) => l.updateErrorVerify,
  'Update checksum is missing or invalid.': (l) => l.updateErrorVerify,
  // Telegram sign-in.
  'Phone number is empty after normalization': (l) => l.telegramEnterPhone,
};

final List<(RegExp, String Function(AppLocalizations, RegExpMatch))> _patterns =
    [
  (
    RegExp(r'^That file is larger than the (.+?)(?: demo)? limit\.$'),
    (l, m) => l.errorFileOverLimit(m[1]!),
  ),
  (
    RegExp(r'^Those files are larger than the (.+?) bundle limit\.$'),
    (l, m) => l.errorFilesOverLimit(m[1]!),
  ),
  (
    RegExp(r'^That file needs more than (\S+) parts\.'),
    (l, m) => l.errorTooManyParts(m[1]!),
  ),
  (
    RegExp(r'^Archive is larger than (.+)\.$'),
    (l, m) => l.errorZipTooLarge(m[1]!),
  ),
  (
    RegExp(r'^Archive expands to more than (.+)\.$'),
    (l, m) => l.errorZipExpandsTooLarge(m[1]!),
  ),
  (
    RegExp(r'^Archive has more than (\S+) entries\.$'),
    (l, m) => l.errorZipTooManyEntries(m[1]!),
  ),
  (
    RegExp(r'^Entry is larger than (.+)\.$'),
    (l, m) => l.errorZipEntryTooLarge(m[1]!),
  ),
  (
    RegExp(r'^Entry "(.+)" is larger than (.+)\.$'),
    (l, m) => '${m[1]}: ${l.errorZipEntryTooLarge(m[2]!)}',
  ),
  (
    RegExp(r'^Selected files are larger than (.+)\.$'),
    (l, m) => l.errorCompressTooLarge(m[1]!),
  ),
  (
    RegExp(r'^Skipped unsafe path: (.+)$'),
    (l, m) => l.errorZipUnsafePath(m[1]!),
  ),
  (
    RegExp(r'^(?:Invalid archive entry name|Not a valid ZIP archive): '),
    (l, m) => l.errorZipInvalid,
  ),
  (
    RegExp(r'^Telegram asked to wait (\d+)s\.$'),
    (l, m) => l.transferFloodWait(int.parse(m[1]!)),
  ),
  (
    RegExp(r'^\w+ (?:is not allowed in |called after dispose)'),
    (l, m) => l.telegramCouldNotContinue,
  ),
  (
    RegExp(r'^(?:Release |Request redirect|Too many request|Current app )'),
    (l, m) => l.updateCheckFailed,
  ),
  (
    RegExp(r'^(?:Download (?:failed|timed out)|Update |The update file )'),
    (l, m) => l.updateErrorDownload,
  ),
];
