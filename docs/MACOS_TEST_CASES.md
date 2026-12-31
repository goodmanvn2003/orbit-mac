# macOS manual test cases

Covers undo, copy and paste, and dragging on branch `feat/macos-organize`.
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

## Known limits, not failures

- Pasting files copied in Finder does not work yet.
- The list does not scroll by itself while you drag.
- When a name is taken, the item gets "(2)". Choosing to replace or skip comes
  in the next part.
- Import, export, and permanent deletion cannot be undone.
