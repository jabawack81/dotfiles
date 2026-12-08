#!/bin/bash
# Launch the user's preferred status bar (waybar, quickshell or caelestia).
# Preference comes from $BAR (greetd session) or ~/.cache/preferred-bar.
# Falls back to waybar if anything goes wrong — waybar is the safe default.
#
# Used by Hyprland exec-once; also called by bar-switch.sh at runtime.

set -u

PREF_FILE="$HOME/.cache/preferred-bar"

# Resolve the preference. An explicit $BAR (set by the greetd session entries)
# wins and is persisted to PREF_FILE so it becomes the single source of truth —
# the respawn loops below key off PREF_FILE to tell a crash (respawn)
# apart from a deliberate bar switch (stop).
bar="${BAR:-}"
if [[ -n "$bar" ]]; then
    mkdir -p "$(dirname "$PREF_FILE")"
    echo "$bar" > "$PREF_FILE"
elif [[ -f "$PREF_FILE" ]]; then
    bar=$(cat "$PREF_FILE" 2>/dev/null || true)
fi
bar="${bar:-waybar}"

# Notifications: dunst handles them in waybar mode; quickshell has its own
# notification server. Only one daemon can own the D-Bus name, so we hand off.
start_dunst() {
    pgrep -x dunst >/dev/null || (dunst &)
}
stop_dunst() {
    pkill -x dunst 2>/dev/null || true
}

# True once the preference names a bar other than $1. A missing or unrecognised
# preference is not a switch, so it can never leave the screen bar-less.
switched_away() {
    local pref
    pref=$(cat "$PREF_FILE" 2>/dev/null || true)
    [[ "$pref" == "qs" ]] && pref=quickshell
    case "$pref" in
        waybar|quickshell|caelestia) [[ "$pref" != "$1" ]] ;;
        *) return 1 ;;
    esac
}

# Same crash-respawn treatment as the shells below. waybar exits when the last
# output goes away (closing the lid on an undocked laptop) and does not always
# recreate its bars when one comes back, so without this you stay bar-less
# until the next login.
start_waybar() {
    start_dunst

    local cmd="waybar"
    # Reuse the existing waybar-launcher.sh which sets up rbenv etc.
    [[ -x "$HOME/.config/waybar/waybar-launcher.sh" ]] && cmd="$HOME/.config/waybar/waybar-launcher.sh"

    local restarts=0
    local window_start; window_start=$(date +%s)

    while true; do
        "$cmd"

        # Deliberate switch? bar-switch writes the new preference first.
        switched_away waybar && exit 0

        local now; now=$(date +%s)
        (( now - window_start > 60 )) && { restarts=0; window_start=$now; }
        restarts=$((restarts + 1))

        if (( restarts > 5 )); then
            notify-send -u critical "Bar launcher" \
                "waybar keeps exiting — giving up" 2>/dev/null || true
            exit 1
        fi

        sleep 1
        switched_away waybar && exit 0   # switched during the pause
    done
}

# Run a quickshell-based shell under a bounded crash-respawn loop: stop on a
# deliberate switch and bail out to waybar if it crash-loops or never loads, so
# the user is never left bar-less.
# Usage: respawn_shell <preference-name> <command> [args...]
respawn_shell() {
    local name="$1"; shift
    local restarts=0 window_start
    window_start=$(date +%s)

    while :; do
        # The crash toast below is sent while no notification server is up,
        # so D-Bus activation starts dunst to show it. Clear it again or it
        # keeps the name and the shell's notifications go dark.
        stop_dunst
        "$@"
        local rc=$?

        # Deliberate switch? bar-switch writes the new preference before killing
        # us and has already spawned a fresh launcher for the other bar.
        switched_away "$name" && exit 0

        # Clean exit or SIGTERM (143) — someone meant it. This also covers
        # bar-switch relaunching the same shell, where respawning would leave
        # two copies running.
        [[ $rc -eq 0 || $rc -eq 143 ]] && exit 0

        # Crash. Count restarts in a rolling 60s window; reset when it's been
        # stable for a while.
        local now; now=$(date +%s)
        (( now - window_start > 60 )) && { restarts=0; window_start=$now; }
        restarts=$((restarts + 1))

        if (( restarts > 5 )); then
            notify-send -u critical "Bar launcher" \
                "$name crashed repeatedly — falling back to waybar" 2>/dev/null || true
            echo waybar > "$PREF_FILE"
            start_waybar
        fi

        notify-send "Bar launcher" "$name crashed — restarting ($restarts)" 2>/dev/null || true
        sleep 1   # brief backoff before respawn
        switched_away "$name" && exit 0
    done
}

# Start quickshell with our own config. quickshell can transiently
# SIGSEGV (e.g. in its Hyprland IPC toplevel tracking); respawn_shell self-heals.
start_quickshell() {
    if ! command -v qs >/dev/null && ! command -v quickshell >/dev/null; then
        notify-send -u critical "Bar launcher" "quickshell not installed — falling back to waybar" 2>/dev/null || true
        # Record the fallback: start_waybar reads the preference to tell a
        # crash (respawn) from a deliberate switch, and would stop on the
        # first exit if this still said quickshell.
        echo waybar > "$PREF_FILE"
        start_waybar
    fi
    local cmd; cmd=$(command -v qs || command -v quickshell)

    # quickshell links Qt's *private* API, so a qt6 upgrade can leave it unable
    # to resolve symbols. Respawning can never fix that, and
    # would burn five restarts and five notifications before giving up — so probe once
    # up front (~30ms) and bail straight to waybar with the actual remedy.
    local probe
    if ! probe=$("$cmd" --version 2>&1) && [[ "$probe" == *"symbol lookup error"* ]]; then
        notify-send -u critical "Bar launcher" \
            "quickshell is ABI-broken against the installed Qt6 — reinstall with: sudo pacman -S quickshell" 2>/dev/null || true
        echo waybar > "$PREF_FILE"
        start_waybar
    fi
    respawn_shell quickshell "$cmd"
}

# caelestia is vendored in this repo (common/caelestia-shell) and its QML
# plugin is built from that same tree by `make caelestia-build`, so nothing
# is installed system-wide and the two versions cannot drift apart.
# Its notification server takes over the D-Bus name, same as our shell.
CAELESTIA_DIR="$HOME/dotfiles/common/caelestia-shell"

start_caelestia() {
    local fallback=""
    if ! command -v qs >/dev/null; then
        fallback="quickshell is not installed"
    elif [[ ! -f "$CAELESTIA_DIR/shell.qml" ]]; then
        fallback="caelestia source missing from the dotfiles"
    elif [[ ! -d "$CAELESTIA_DIR/build/qml" ]]; then
        fallback="caelestia plugin not built — run: make caelestia-build"
    fi

    if [[ -n "$fallback" ]]; then
        notify-send -u critical "Bar launcher" "$fallback — falling back to waybar" 2>/dev/null || true
        # Record the fallback: start_waybar reads the preference to tell a
        # crash (respawn) from a deliberate switch.
        echo waybar > "$PREF_FILE"
        start_waybar
    fi

    export QML_IMPORT_PATH="$CAELESTIA_DIR/build/qml${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
    respawn_shell caelestia qs -p "$CAELESTIA_DIR"
}

case "$bar" in
    caelestia)     start_caelestia ;;
    quickshell|qs) start_quickshell ;;
    waybar|*)      start_waybar ;;
esac
