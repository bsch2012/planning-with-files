#!/bin/bash
# Initialize an isolated planning session with a unique UUID folder
# Usage: ./init-isolated-session.sh [project-name]
#
# Creates: .planning/{uuid}/task_plan.md, findings.md, progress.md
# Writes active session ID to: .planning/.current-session
#
# Use this when running multiple tasks in parallel to avoid file conflicts.

set -e

PROJECT_NAME="${1:-project}"
DATE=$(date +%Y-%m-%d)

# Generate UUID (cross-platform)
if command -v uuidgen &>/dev/null; then
    SESSION_ID=$(uuidgen | tr '[:upper:]' '[:lower:]')
elif command -v python3 &>/dev/null; then
    SESSION_ID=$(python3 -c "import uuid; print(uuid.uuid4())")
elif command -v python &>/dev/null; then
    SESSION_ID=$(python -c "import uuid; print(uuid.uuid4())")
else
    # Fallback: timestamp + random
    SESSION_ID="$(date +%s)-$$"
fi

SESSION_DIR=".planning/$SESSION_ID"

echo "Initializing isolated planning session"
echo "Session ID: $SESSION_ID"
echo "Directory:  $SESSION_DIR"
echo ""

mkdir -p "$SESSION_DIR"

# Write session ID as current active session
echo "$SESSION_ID" > .planning/.current-session

# Create task_plan.md
cat > "$SESSION_DIR/task_plan.md" << EOF
# Task Plan: $PROJECT_NAME

## Goal
[One sentence describing the end state]

## Session ID
$SESSION_ID

## Current Phase
Phase 1

## Phases

### Phase 1: Requirements & Discovery
- [ ] Understand user intent
- [ ] Identify constraints
- [ ] Document in findings.md
- **Status:** in_progress

### Phase 2: Planning & Structure
- [ ] Define approach
- [ ] Create project structure
- **Status:** pending

### Phase 3: Implementation
- [ ] Execute the plan
- [ ] Write to files before executing
- **Status:** pending

### Phase 4: Testing & Verification
- [ ] Verify requirements met
- [ ] Document test results
- **Status:** pending

### Phase 5: Delivery
- [ ] Review outputs
- [ ] Deliver to user
- **Status:** pending

## Decisions Made
| Decision | Rationale |
|----------|-----------|

## Errors Encountered
| Error | Resolution |
|-------|------------|
EOF
echo "Created $SESSION_DIR/task_plan.md"

# Create findings.md
cat > "$SESSION_DIR/findings.md" << EOF
# Findings & Decisions

## Session ID
$SESSION_ID

## Requirements
-

## Research Findings
-

## Technical Decisions
| Decision | Rationale |
|----------|-----------|

## Issues Encountered
| Issue | Resolution |
|-------|------------|

## Resources
-
EOF
echo "Created $SESSION_DIR/findings.md"

# Create progress.md
cat > "$SESSION_DIR/progress.md" << EOF
# Progress Log

## Session ID
$SESSION_ID

## Session: $DATE

### Current Status
- **Phase:** 1 - Requirements & Discovery
- **Started:** $DATE

### Actions Taken
-

### Test Results
| Test | Expected | Actual | Status |
|------|----------|--------|--------|

### Errors
| Error | Resolution |
|-------|------------|
EOF
echo "Created $SESSION_DIR/progress.md"

echo ""
echo "Isolated session ready!"
echo "Files: $SESSION_DIR/{task_plan,findings,progress}.md"
echo ""
echo "To switch to this session in another terminal:"
echo "  echo '$SESSION_ID' > .planning/.current-session"
echo ""
echo "To list all sessions:"
echo "  ls .planning/"
