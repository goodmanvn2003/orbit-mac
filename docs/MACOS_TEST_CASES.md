# macOS manual test cases

Covers undo, copy and paste, dragging, names, Trash, import, and export.
Mark each result Pass or Fail, and note what you saw if it failed.

## Before you start

1. Open the app from the repository folder:

   ```bash
   open app/build/macos/Build/Products/Debug/orbit.app
   ```

2. Use files you don't need. Make a folder named `Test` and import four small
   files into it, called A, B, C, and D below.
3. Inside `Test`, make two folders named `One` and `Two`.

Unless a case says otherwise, start in `Test` with all four files there. Undo
your changes with Command-Z between cases.

## Undo and redo

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 1 | Select A and press Command-Delete. | A goes to Trash without a question. A message offers Undo. | |
| 2 | Press Command-Z. | A is back in `Test`. | |
| 3 | Press Shift-Command-Z, then Command-Z. | A goes to Trash again, then comes back. | |
| 4 | Move A to Trash and click Undo in the message. | A is back, and Undo in the Edit menu no longer refers to it. | |
| 5 | Rename A, then open the Edit menu. | It says "Undo Rename". Choosing it brings the old name back. | |
| 6 | Make a new folder, then press Command-Z. | The folder goes to Trash. | |
| 7 | Make a new folder, import a file into it, then press Command-Z. | The folder stays, and a message says it has items in it. | |
| 8 | Open A, delete it in the viewer, and press Command-Z in the file list. | The viewer does not ask first. A comes back. | |
| 9 | Click the search field, type a word, and press Command-Z. | Only the text changes. No file action is undone. | |

## Copy, paste, and duplicate

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 10 | Select A and B, press Command-C, open `One`, and press Command-V. | Copies are in `One`. The originals are still in `Test`. | |
| 11 | Press Command-Z. | The copies go to Trash. The originals are untouched. | |
| 12 | Copy A, open `Two`, and press Option-Command-V. | A moves to `Two` and is no longer in `Test`. | |
| 13 | Select B and press Command-D. | A copy with "(2)" in its name appears beside B. | |
| 14 | Copy A in Orbit, copy some text in another app, then press Command-V in Orbit. | Nothing is pasted. A message says to copy files in Orbit first. | |
| 15 | Copy A in Orbit, then paste into TextEdit. | Nothing is pasted, not even the file name. | |

## Dragging

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 16 | Select A and B and drag them onto `One`. | A label says "2 items", `One` is outlined, and both files move there. | |
| 17 | Press Command-Z. | Both files are back in `Test`. | |
| 18 | Hold Option and drag C onto `One`. | The label shows a plus sign. C is in both places. | |
| 19 | Drag D onto `Two` and keep holding until it opens, then let go in the empty space. | D is in `Two`. | |
| 20 | Drag A onto a folder in the sidebar. | A moves to that folder. | |
| 21 | Drag A onto Trash in the sidebar. | A goes to Trash without a question. | |
| 22 | Start dragging A, press Escape, and let go over `One`. | The label disappears and nothing moves. | |
| 23 | Drag A to the empty space below the files and let go. | Nothing changes. | |
| 24 | Double-click a file several times at normal speed. | It opens every time and never starts a drag. | |
| 25 | Repeat case 16 in grid view (Command-1). | Same result as in the list. | |

## Safety

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 26 | In Trash, choose Delete permanently for a test file, then Cancel. | Orbit asks first, and Cancel keeps the file. | |
| 27 | Choose Empty Trash, then Cancel. | Orbit asks first, and Cancel keeps everything. | |
| 28 | Open Help > Keyboard shortcuts. | The new shortcuts and drag actions are listed. | |

## Taken names

Put a file with the same name but different content in both `Test` and `One`.

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 29 | Drag the file from `Test` onto `One`, then Cancel. | Orbit asks what to do. Cancel changes nothing. | |
| 30 | Drag it again and choose Keep both. | `One` has both, and the moved one ends in "(2)". | |
| 31 | Undo, drag it again, and choose Replace. | `One` has only the moved file. The old one is in Trash. | |
| 32 | Press Command-Z. | Both files are back where they were. | |
| 33 | Repeat with two taken names and turn on "Apply to all". | One answer covers both. | |
| 34 | Move a folder onto a place that has a folder with the same name, and choose Merge. | One folder with everything in it. Files with the same name are both kept. | |
| 35 | Press Command-Z. | Both folders are back as they were. | |

## Renaming

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 36 | Select a file and press Return. | The name becomes editable in the list, with everything before the extension selected. | |
| 37 | Type a new name and press Return, then Command-Z. | The name changes, then changes back. | |
| 38 | Start renaming, type, and press Escape. | The old name stays. | |
| 39 | Start renaming, type, and click another file. | The new name is saved. | |
| 40 | Change the extension. | Orbit asks whether to keep it. | |
| 41 | Use a name that is already in the folder. | A message says it is taken, and you can keep editing. | |
| 42 | Select three files and press Return. Try each of the three modes. | Old and new names are shown before anything changes. | |
| 43 | Rename in grid view (Command-1). | Same as in the list. | |

## Trash

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 44 | Move a folder with files and a single file to Trash, then open Trash. | Each shows its size, and the top shows the count and total size. | |
| 45 | Search, and sort by name, date, and size. | The list follows. | |
| 46 | Double-click the folder. | Its files are listed, with a way back above them. | |
| 47 | Restore one file from inside it and choose a folder. | Only that file is restored there. | |
| 48 | Restore another one with "Restore folder too". | The whole folder comes back. | |
| 49 | Choose to delete a test file permanently, then press Return. | The question states the size. Return cancels. | |

## Import

Use a folder in Finder with a few files and a subfolder.

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 50 | Press Command-O and pick the folder. | The folder appears with its subfolder. The one in Finder is unchanged. | |
| 51 | Drag a file from Finder onto the open list. | It is added to the open folder. | |
| 52 | Drag a file from Finder onto a folder in the list, then onto one in the sidebar. | The folder is outlined, and the file goes into it. | |
| 53 | Drag a file from Finder and rest on a folder for a second. | The folder opens, and you can drop inside. | |
| 54 | Drag a file from Finder onto Trash. | Nothing is added. | |
| 55 | Copy two files in Finder and press Command-V in Orbit. | Both are added. | |
| 56 | Import a file whose name is taken. | Orbit asks to keep both, replace, or skip. | |
| 57 | Import a file that is in the vault already. | Orbit offers to skip it. | |
| 58 | Import a folder with over 100 files. Pause, resume, then cancel. | The count and size are shown first. Pausing stops the count. Files added before the cancel stay. | |
| 59 | Import a file over 1 GB and cancel partway. | It stops within a few seconds and does not appear. | |

## Export

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 60 | Select a folder and a file, and press Command-E. | The panel says that exported files are not encrypted. Both are saved, with the folder's contents. | |
| 61 | Export the same items to the same place. | Orbit asks about each. The folder can be merged but not replaced. | |
| 62 | Export a large file and cancel. | No partial file is left. | |
| 63 | Choose the whole vault export in Settings. | Everything is saved with its folders. | |

## Transfers

| # | Steps | Expected | Result |
| --- | --- | --- | --- |
| 64 | Open Transfers after an import and choose Clear beside Completed. | The completed list goes away. The files stay, and so do unfinished or failed transfers. | |

## Known limits, not failures

- Pasting files copied in Finder does not work yet.
- The list does not scroll by itself while you drag.
- Restoring a file whose name is taken adds "(2)" without asking.
- Import only takes files and folders. Photos dragged straight out of Photos or
  attachments out of Mail may not work, because those are not files yet.
- Quitting or locking Orbit stops an import. Files added until then stay.
- Files in Trash cannot be previewed yet.
- In Recent and Categories, photo tiles without a visible name are renamed in a
  dialog.
- Import, export, and permanent deletion cannot be undone.
