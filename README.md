# PhotoViewerMax

A small personal macOS app for culling photos: open a folder, page through the
photos in it, flag/reject them, zoom in to check detail, and move the
rejects into a subfolder. Built for personal use — not distributed, not
signed with a Developer ID, not on the App Store.

## Keyboard Shortcuts

| Key | Action |
|---|---|
| P | Flag |
| U | Unflag |
| X or Delete | Reject |
| Z | Cycle flag status (none → flagged → rejected → none) |
| ← / → | Previous / Next photo |
| Space | Toggle zoom (fit ↔ zoomed in), like Lightroom's Loupe view |
| + / - | Zoom in / out |
| Trackpad pinch | Zoom |
| Drag (while zoomed) | Pan |

Flag/reject state is saved per folder in a hidden `.photoviewer-state.json`
file, so it's remembered if you quit and reopen the same folder later.

The "Move Rejected…" button creates (or reuses) a `Rejected` subfolder
inside the folder you're viewing and moves every rejected photo into it.

## Running It

### Option A — from Xcode (for making changes)

Open `PhotoViewerMax.xcodeproj` and press Cmd+R. Requires Xcode installed.

### Option B — as a standalone app (for everyday use)

Run the build script from Terminal:

```
./build.sh
```

This builds a Release version and installs it to `~/Applications/PhotoViewerMax.app`,
then launches it. After that, you can just double-click
`PhotoViewerMax.app` in your `~/Applications` folder (or drag it to the
Dock) like any other app — no Xcode or Terminal needed.

**Run `./build.sh` again any time you (or an assistant) change the code** —
the `~/Applications` copy does not auto-update, so re-running the script is
how you pick up new changes.

## Project Structure

```
PhotoViewerMax/
  PhotoViewerApp.swift       App entry point
  ContentView.swift          Root view (folder picker vs browser)
  Models/                    PhotoStatus, PhotoItem, PhotoLibrary, sidecar persistence
  Views/                     Folder picker, main image view, filmstrip
  Support/                   Thumbnail/image caching, zoom state, keyboard shortcuts
```
