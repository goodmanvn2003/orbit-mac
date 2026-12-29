import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/format.dart';
import '../ui/orbit_icons.dart';
import '../ui/tokens.dart';
import 'library_view_store.dart';

enum _SortMenuAction {
  name,
  date,
  size,
  type,
  ascending,
  descending,
  foldersFirst,
}

LibraryViewSettings _applySort(
  LibraryViewSettings settings,
  _SortMenuAction action,
) {
  // Direction and folder order only show once a sort field is chosen.
  final field = settings.sortField == LibrarySortField.defaultOrder
      ? LibrarySortField.name
      : settings.sortField;
  return switch (action) {
    _SortMenuAction.name => settings.copyWith(sortField: LibrarySortField.name),
    _SortMenuAction.date => settings.copyWith(sortField: LibrarySortField.date),
    _SortMenuAction.size => settings.copyWith(sortField: LibrarySortField.size),
    _SortMenuAction.type => settings.copyWith(sortField: LibrarySortField.type),
    _SortMenuAction.ascending =>
      settings.copyWith(ascending: true, sortField: field),
    _SortMenuAction.descending =>
      settings.copyWith(ascending: false, sortField: field),
    _SortMenuAction.foldersFirst => settings.copyWith(
        foldersFirst: !settings.foldersFirst,
        sortField: field,
      ),
  };
}

/// Sort menu for library rows, shared by the phone view bar and Mac toolbar.
class LibrarySortButton extends StatelessWidget {
  const LibrarySortButton({
    super.key,
    required this.settings,
    required this.onChanged,
    this.size = 48,
  });

  final LibraryViewSettings settings;
  final ValueChanged<LibraryViewSettings> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    PopupMenuItem<_SortMenuAction> field(
      _SortMenuAction action,
      LibrarySortField field,
      String label,
      OrbitGlyph glyph,
    ) {
      final selected = settings.sortField == field;
      return PopupMenuItem(
        key: ValueKey('library-sort-${field.name}'),
        value: action,
        child: Row(
          children: [
            OrbitIcon(
              selected ? OrbitGlyph.check : glyph,
              size: 20,
              color: selected ? OrbitColors.accent : OrbitColors.textSecondary,
            ),
            const SizedBox(width: OrbitSpacing.three),
            Text(label),
          ],
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: PopupMenuButton<_SortMenuAction>(
        key: const ValueKey('library-sort-button'),
        tooltip: l10n.librarySortTooltip,
        padding: EdgeInsets.zero,
        icon: OrbitIcon(
          OrbitGlyph.sort,
          size: 20,
          color: settings.sortField != LibrarySortField.defaultOrder
              ? OrbitColors.accent
              : OrbitColors.textPrimary,
        ),
        onSelected: (action) => onChanged(_applySort(settings, action)),
        itemBuilder: (context) => [
          field(
            _SortMenuAction.name,
            LibrarySortField.name,
            l10n.libraryRenameNameLabel,
            OrbitGlyph.sort,
          ),
          field(
            _SortMenuAction.date,
            LibrarySortField.date,
            l10n.librarySortDate,
            OrbitGlyph.recent,
          ),
          field(
            _SortMenuAction.size,
            LibrarySortField.size,
            l10n.detailsSize,
            OrbitGlyph.search,
          ),
          field(
            _SortMenuAction.type,
            LibrarySortField.type,
            l10n.detailsType,
            OrbitGlyph.tag,
          ),
          const PopupMenuDivider(),
          PopupMenuItem(
            key: const ValueKey('library-sort-ascending'),
            value: _SortMenuAction.ascending,
            child: _CheckRow(settings.ascending, l10n.librarySortAscending),
          ),
          PopupMenuItem(
            key: const ValueKey('library-sort-descending'),
            value: _SortMenuAction.descending,
            child: _CheckRow(!settings.ascending, l10n.librarySortDescending),
          ),
          PopupMenuItem(
            key: const ValueKey('library-sort-folders-first'),
            value: _SortMenuAction.foldersFirst,
            child: _CheckRow(
              settings.foldersFirst,
              l10n.librarySortFoldersFirst,
            ),
          ),
        ],
      ),
    );
  }
}

/// File type filter for library rows.
class LibraryFilterButton extends StatelessWidget {
  const LibraryFilterButton({
    super.key,
    required this.settings,
    required this.onChanged,
    this.size = 48,
  });

  final LibraryViewSettings settings;
  final ValueChanged<LibraryViewSettings> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      width: size,
      height: size,
      child: PopupMenuButton<FileFilter>(
        key: const ValueKey('library-filter-button'),
        tooltip: l10n.libraryFilterTooltip,
        padding: EdgeInsets.zero,
        icon: OrbitIcon(
          OrbitGlyph.filter,
          size: 20,
          color: settings.typeFilter == FileFilter.all
              ? OrbitColors.textPrimary
              : OrbitColors.accent,
        ),
        onSelected: (filter) => onChanged(
          settings.copyWith(typeFilter: filter),
        ),
        itemBuilder: (context) => [
          for (final filter in FileFilter.values)
            PopupMenuItem(
              key: ValueKey('library-filter-${filter.name}'),
              value: filter,
              child: _CheckRow(
                settings.typeFilter == filter,
                localizedFilterLabel(filter, l10n),
              ),
            ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow(this.checked, this.label);

  final bool checked;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          child: checked
              ? OrbitIcon(
                  OrbitGlyph.check,
                  size: 20,
                  color: OrbitColors.accent,
                )
              : null,
        ),
        const SizedBox(width: OrbitSpacing.three),
        Text(label),
      ],
    );
  }
}
