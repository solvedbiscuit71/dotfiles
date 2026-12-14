# dragterm

Native macOS drag source for the terminal: [`drag`](https://github.com/Wevah/dragterm) (MIT).
This repo ships a prebuilt arm64 binary at `dragterm/bin/drag`, symlinked to
`$HOME/.local/bin/drag` by `install-config`.

Why it exists: `fd`, `fzf`, `rg` and TUI file managers are the fastest way to find a
file, but the destination is often GUI-only — a browser upload field, an issue
comment box, a Mail/Slack composer, a Finder window — and those accept nothing but
a drag. `drag` bridges that gap with a real `NSDraggingSession`, so the drop target
sees a normal file drag from a normal app.

[dragon](https://github.com/mwh/dragon) does the same job on X11/Wayland, but not
here: GTK3's macOS (Quartz) backend has every drag/drop entry point stubbed out
(`gdk/quartz/gdkdnd-quartz.c`: `find_window`, `drag_motion`, `drag_drop`, …, all
`/* FIXME: Implement */`), which is why the window would appear and never drag.

## Usage

```sh
drag <files...>
```

A transparent 256×256 window with the file's icon appears under the cursor and
prints `Dragging <path>` (or `Dragging N files`).

- **Press and drag** the icon into any app that accepts file drops.
- Cancel by pressing `Esc`, `q`, `Ctrl-C`, `Ctrl-D`, or moving the cursor out of
  the window before pressing.
- Exits after one drag.
- Drop onto the Trash and the files are moved to the Trash (`recycleURLs:`).

Examples:

```sh
# pick a file, drag it into a web upload field
fd -e zip '^dist' | fzf | xargs drag

# screenshot straight into an issue comment
screencapture -i /tmp/shot.png && drag /tmp/shot.png

# multiple files in one drag
drag build/*.ipa

# yazi: bind `*` in keymap.toml (see ../yazi/keymap.toml); lf: same idea
drag %s &
```

## Notes and limitations

- **Source only.** No `--target` sink like `dragon --target`; for the drop-in
  direction, paste a file (`osascript` / Finder) instead.
- One-shot: no shelf or `--keep`; it exits when the drag ends.
- Needs a logged-in GUI session, and it puts stdin in raw mode while waiting, so
  background it from TUIs.
- Built against `10.13`; runs on Apple silicon. On Intel you need to rebuild.

## Build

Upstream `Info.plist` contains unexpanded Xcode variables, so render it first and
embed it as `__TEXT,__info_plist`. Without that a bare (non-bundled) binary reports
`(null)` for `drag --version`.

```sh
git clone https://github.com/Wevah/dragterm
sed -e 's/$(PRODUCT_BUNDLE_IDENTIFIER)/org.derailer.dragterm/' \
    -e 's/$(CURRENT_PROJECT_VERSION)/26/' \
    -e 's/$(MACOSX_DEPLOYMENT_TARGET)/10.13/' \
    dragterm/dragterm/Info.plist > /tmp/Info.plist
clang -fobjc-arc -fmodules -mmacosx-version-min=10.13 -framework Cocoa \
  -sectcreate __TEXT __info_plist /tmp/Info.plist \
  dragterm/dragterm/main.m dragterm/dragterm/DTDraggingSourceView.m -o drag
```

Only Command Line Tools are required (no Xcode). The linker ad-hoc signs the
result, which is enough for local execution. With Xcode installed you can also
open `dragterm.xcodeproj` and build the app target.
