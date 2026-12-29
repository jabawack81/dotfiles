# Local changes to the vendored caelestia shell

Everything here is ours, not upstream. `make caelestia-update` preserves
files whose names contain `Custom` and this file; anything else listed
below lives in an upstream file and **must be re-applied by hand after an
update**.

## Preserved automatically

- `modules/bar/components/CustomStatus.qml` — a bar entry driven by one of
  the dotfiles status scripts. The scripts emit waybar's JSON, so the
  waybar bars and this one cannot disagree about what they report.
- `modules/bar/popouts/CustomCaffeine.qml` — the power-state picker shown
  when the caffeine entry is hovered. It reads the current state from the
  file caffeine-toggle.sh writes and shells out to the same script to
  change it.
- `modules/bar/components/status/CustomStatusIcon.qml` — the icon-only
  variant that lives in the StatusIcons island, for scripts whose whole
  state is in `class` (caffeine, bedtime).

## Re-apply after every update

- `modules/bar/Bar.qml` — two `DelegateChoice` blocks at the end of the
  `DelegateChooser`, registering the `gpu` and `fan` entry ids against
  `CustomStatus`. Entry ids are free-form strings in the config, so
  nothing else needs changing.
- `modules/bar/components/StatusIcons.qml` — `caffeine` and `bedtime`
  `DelegateChoice` blocks. The caffeine one sets `name: "caffeine"`, which
  is what the island's existing hover handling uses to choose a popout, so
  no change to `handleHover` is needed.
- `modules/bar/popouts/Content.qml` — a `Popout` registering the
  `caffeine` name against `CustomCaffeine`.
- `modules/Shortcuts.qml` — a `launcherToggle` `CustomShortcut` after
  `launcherInterrupt`. Upstream's `launcher` toggles on release, which a
  `hyprctl dispatch global` never sends, so keybinds that go through
  `shell-action.sh` could not open the launcher. This toggles the same
  `ShellState` flag on press.
- `modules/bar/components/workspaces/Workspace.qml` — `font.bold: true` and
  `font.pointSize` (body medium, one step up from the default small) on the
  `textComponent`, so the workspace numbers (`displayType: "text"` in
  `shell.json`) are readable. Upstream has no config option for either.
  Same file: `fgColour` uses `m3outline` for empty workspaces (upstream
  `m3outlineVariant` layered down, which is nearly invisible).

The entries themselves are turned on in `common/caelestia/shell.json`.
Listing `bar.entries` replaces the default list outright, so that file
enumerates the upstream entries too; check it against upstream's defaults
after an update in case new ones were added.

## Checking

`make caelestia-verify` compares this tree with the upstream tag named in
UPSTREAM and fails if any upstream line or file has gone missing. Our
changes must only ever add: a deletion means an edit clobbered something,
and that stays invisible until the shell quietly drops a component at
runtime. Removing one `colour: root.colour` binding once cost the
bluetooth, battery and lock icons, with nothing in the logs.
