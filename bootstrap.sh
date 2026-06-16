#!/bin/bash
# bootstrap.sh - Recreate the working oMLX state from scratch
# Run this if /tmp/omlx gets cleaned up or the server needs rebuilding.
# Target: oMLX rc2 at commit 3f89329, editable install in venv.

set -euo pipefail

REPO_URL="https://github.com/jundot/omlx"
COMMIT="3f89329"
WORK_DIR="/tmp/omlx"
VENV_DIR="$WORK_DIR/.venv"
LOCKFILE_DIR="$(cd "$(dirname "$0")" && pwd)"
LOCKFILE="$LOCKFILE_DIR/requirements-locked.txt"

echo "=== Step 1: Clone repo at pinned commit ==="
if [ -d "$WORK_DIR" ]; then
  echo "  $WORK_DIR exists, skipping clone"
  cd "$WORK_DIR"
  git fetch origin
  git checkout "$COMMIT"
else
  git clone "$REPO_URL" "$WORK_DIR"
  cd "$WORK_DIR"
  git checkout "$COMMIT"
fi

echo "=== Step 2: Create venv ==="
python3 -m venv "$VENV_DIR"

echo "=== Step 3: Install locked dependencies ==="
"$VENV_DIR/bin/pip" install -r "$LOCKFILE"

echo "=== Step 4: Install omlx editable (no deps — already locked) ==="
"$VENV_DIR/bin/pip" install -e "$WORK_DIR" --no-deps

echo "=== Step 5: Verify ==="
"$VENV_DIR/bin/python" -c "import omlx; print('omlx version:', omlx.__version__)"

echo ""
echo "=== Done ==="
echo "Start the server with:"
echo ""
echo "  nohup /tmp/omlx/.venv/bin/omlx serve \\"
echo "    --model-dir /Volumes/SCRATCH_NVM/omlx/models \\"
echo "    --port 1234 --host 127.0.0.1 \\"
echo "    --memory-guard-gb 55 \\"
echo "    --paged-ssd-cache-dir /Volumes/SCRATCH_NVM/omlx-cache \\"
echo "    --hot-cache-max-size 8GB \\"
echo "    --max-concurrent-requests 4 \\"
echo "    --sse-keepalive-mode off \\"
echo "    > /tmp/omlx-server.log 2>&1 &"
