#!/bin/bash

STATE_DIR="$HOME/.keepmeawake"
PID_FILE="$STATE_DIR/pid"
START_FILE="$STATE_DIR/start"
DURATION_FILE="$STATE_DIR/duration"

if ! command -v caffeinate >/dev/null 2>&1; then
    echo "✗ caffeinate not found (this tool requires macOS)." >&2
    exit 1
fi

mkdir -p "$STATE_DIR"

cleanup_state() {
    rm -f "$PID_FILE" "$START_FILE" "$DURATION_FILE"
}

is_running() {
    if [[ ! -f "$PID_FILE" ]]; then
        return 1
    fi

    local pid
    pid=$(cat "$PID_FILE")

    if kill -0 "$pid" 2>/dev/null && [[ "$(ps -p "$pid" -o comm= 2>/dev/null)" == *caffeinate* ]]; then
        return 0
    fi

    cleanup_state
    return 1
}

start_keepmeawake() {
    if is_running; then
        echo "⚠ keepmeawake is already running."
        status_keepmeawake
        return 1
    fi

    local minutes="${1:-0}"
    local duration=0

    if [[ "$minutes" != "0" ]]; then
        if ! [[ "$minutes" =~ ^[0-9]+$ ]] || [[ "$minutes" -le 0 ]]; then
            echo "Usage: keepmeawake [minutes]"
            return 1
        fi

        duration=$((minutes * 60))
    fi

    if [[ "$duration" -eq 0 ]]; then
        caffeinate -dimsu &
    else
        caffeinate -dimsu -t "$duration" &
    fi

    local pid=$!

    echo "$pid" > "$PID_FILE"
    date +%s > "$START_FILE"
    echo "$duration" > "$DURATION_FILE"

    if [[ "$duration" -eq 0 ]]; then
        echo "✓ Mac will stay awake indefinitely."
    else
        echo "✓ Mac will stay awake for $minutes minutes."
    fi

    echo "  PID: $pid"
}

status_keepmeawake() {
    if ! is_running; then
        echo "✗ keepmeawake is not running."
        return 1
    fi

    local pid
    local start
    local duration
    local now
    local elapsed
    local remaining

    pid=$(cat "$PID_FILE" 2>/dev/null)
    start=$(cat "$START_FILE" 2>/dev/null); start=${start:-0}
    duration=$(cat "$DURATION_FILE" 2>/dev/null); duration=${duration:-0}
    now=$(date +%s)

    echo "✓ keepmeawake is running"
    echo "  PID: $pid"

    if [[ "$duration" -eq 0 ]]; then
        echo "  Duration: indefinite"
        return 0
    fi

    elapsed=$((now - start))
    remaining=$((duration - elapsed))

    if [[ "$remaining" -le 0 ]]; then
        echo "  Time remaining: finishing..."
        return 0
    fi

    local hours=$((remaining / 3600))
    local minutes=$(((remaining % 3600) / 60))
    local seconds=$((remaining % 60))

    if [[ "$hours" -gt 0 ]]; then
        echo "  Time remaining: ${hours}h ${minutes}m"
    elif [[ "$minutes" -gt 0 ]]; then
        echo "  Time remaining: ${minutes}m ${seconds}s"
    else
        echo "  Time remaining: ${seconds}s"
    fi
}

stop_keepmeawake() {
    if ! is_running; then
        echo "✗ keepmeawake is not running."
        return 1
    fi

    local pid
    pid=$(cat "$PID_FILE")

    kill "$pid" 2>/dev/null

    cleanup_state

    echo "✓ keepmeawake stopped."
}

case "$1" in
    "")
        start_keepmeawake
        ;;

    status)
        status_keepmeawake
        ;;

    stop)
        stop_keepmeawake
        ;;

    *)
        if [[ "$1" =~ ^[0-9]+$ ]]; then
            start_keepmeawake "$1"
        else
            echo "Usage:"
            echo "  keepmeawake          Keep Mac awake indefinitely"
            echo "  keepmeawake <minutes> Keep Mac awake for N minutes"
            echo "  keepmeawake status   Show current status"
            echo "  keepmeawake stop     Stop keepawake"
            exit 1
        fi
        ;;
esac