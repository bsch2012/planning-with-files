#!/bin/bash
# Check completion status for an isolated planning session
# Always exits 0 — uses stdout for status reporting
# Used by Stop hook to report task completion status
#
# Usage:
#   ./check-complete-isolated.sh               # uses .planning/.current-session
#   ./check-complete-isolated.sh <session-id>  # checks specific session
#   ./check-complete-isolated.sh --all         # checks all sessions

set -e

# Determine which session(s) to check
if [ "$1" = "--all" ]; then
    # Check all sessions
    if [ ! -d ".planning" ]; then
        echo "[planning-with-files] No .planning directory found."
        exit 0
    fi

    SESSIONS=$(ls .planning/ | grep -v '^\.' || true)
    if [ -z "$SESSIONS" ]; then
        echo "[planning-with-files] No isolated sessions found."
        exit 0
    fi

    echo "[planning-with-files] Checking all isolated sessions..."
    echo ""
    for SID in $SESSIONS; do
        PLAN_FILE=".planning/$SID/task_plan.md"
        if [ -f "$PLAN_FILE" ]; then
            TOTAL=$(grep -c "### Phase" "$PLAN_FILE" || true)
            COMPLETE=$(grep -cF "**Status:** complete" "$PLAN_FILE" || true)
            echo "  Session $SID: $COMPLETE/$TOTAL phases complete"
        fi
    done
    exit 0
fi

# Single session mode
if [ -n "$1" ]; then
    SESSION_ID="$1"
elif [ -f ".planning/.current-session" ]; then
    SESSION_ID=$(cat .planning/.current-session)
else
    # Fallback to root task_plan.md for non-isolated sessions
    PLAN_FILE="${1:-task_plan.md}"
    if [ ! -f "$PLAN_FILE" ]; then
        echo "[planning-with-files] No task_plan.md found — no active planning session."
        exit 0
    fi

    TOTAL=$(grep -c "### Phase" "$PLAN_FILE" || true)
    COMPLETE=$(grep -cF "**Status:** complete" "$PLAN_FILE" || true)
    IN_PROGRESS=$(grep -cF "**Status:** in_progress" "$PLAN_FILE" || true)
    PENDING=$(grep -cF "**Status:** pending" "$PLAN_FILE" || true)

    : "${TOTAL:=0}" "${COMPLETE:=0}" "${IN_PROGRESS:=0}" "${PENDING:=0}"

    if [ "$COMPLETE" -eq "$TOTAL" ] && [ "$TOTAL" -gt 0 ]; then
        echo "[planning-with-files] ALL PHASES COMPLETE ($COMPLETE/$TOTAL)"
    else
        echo "[planning-with-files] Task in progress ($COMPLETE/$TOTAL phases complete)"
        [ "$IN_PROGRESS" -gt 0 ] && echo "[planning-with-files] $IN_PROGRESS phase(s) still in progress."
        [ "$PENDING" -gt 0 ] && echo "[planning-with-files] $PENDING phase(s) pending."
    fi
    exit 0
fi

PLAN_FILE=".planning/$SESSION_ID/task_plan.md"

if [ ! -f "$PLAN_FILE" ]; then
    echo "[planning-with-files] Session $SESSION_ID not found."
    exit 0
fi

TOTAL=$(grep -c "### Phase" "$PLAN_FILE" || true)
COMPLETE=$(grep -cF "**Status:** complete" "$PLAN_FILE" || true)
IN_PROGRESS=$(grep -cF "**Status:** in_progress" "$PLAN_FILE" || true)
PENDING=$(grep -cF "**Status:** pending" "$PLAN_FILE" || true)

# Fallback to inline format
if [ "$COMPLETE" -eq 0 ] && [ "$IN_PROGRESS" -eq 0 ] && [ "$PENDING" -eq 0 ]; then
    COMPLETE=$(grep -c "\[complete\]" "$PLAN_FILE" || true)
    IN_PROGRESS=$(grep -c "\[in_progress\]" "$PLAN_FILE" || true)
    PENDING=$(grep -c "\[pending\]" "$PLAN_FILE" || true)
fi

: "${TOTAL:=0}" "${COMPLETE:=0}" "${IN_PROGRESS:=0}" "${PENDING:=0}"

echo "[planning-with-files] Session: $SESSION_ID"
if [ "$COMPLETE" -eq "$TOTAL" ] && [ "$TOTAL" -gt 0 ]; then
    echo "[planning-with-files] ALL PHASES COMPLETE ($COMPLETE/$TOTAL)"
else
    echo "[planning-with-files] Task in progress ($COMPLETE/$TOTAL phases complete)"
    [ "$IN_PROGRESS" -gt 0 ] && echo "[planning-with-files] $IN_PROGRESS phase(s) still in progress."
    [ "$PENDING" -gt 0 ] && echo "[planning-with-files] $PENDING phase(s) pending."
fi
exit 0
