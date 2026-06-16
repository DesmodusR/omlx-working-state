# oMLX Working State — Walkthrough

## What Happened

On June 15-16, 2026, we had a 14-hour stable run with oMLX rc2.
Then we tried upgrading to v0.4.4 stable by copying 7 files into the app bundle.
When that destabilized things, we cleaned up and reverted — but accidentally deleted the `.venv` inside `/tmp/omlx` that was the actual running server.

## What We Learned

The server was **never** running from the app bundle's Python.
It was always from `/tmp/omlx/.venv/bin/omlx` — a virtual environment inside the source tree.

After cleanup, the server fell back to the bundled Python 3.11, which had different packages,
different MLX bindings, and potentially different Metal behavior. That's likely why
performance was different after the revert — even though the code was identical.

## How to Recreate (if it breaks again)

Everything needed is in this directory:

| File | Purpose |
|------|---------|
| `bootstrap.sh` | One-command rebuild: clone, venv, lockfile, install |
| `requirements-locked.txt` | Exact version of every Python package |
| `RECONSTRUCTION_WORKING_STATE_2026-06-16.md` | Full timeline and context |
| `settings.json` (copy below) | Server settings |

### Quick Start

```bash
# 1. Run the bootstrap
./path/to/Warp_Core/bootstrap.sh

# 2. Start the server
nohup /tmp/omlx/.venv/bin/omlx serve \
  --model-dir /Volumes/SCRATCH_NVM/omlx/models \
  --port 1234 --host 127.0.0.1 \
  --memory-guard-gb 55 \
  --paged-ssd-cache-dir /Volumes/SCRATCH_NVM/omlx-cache \
  --hot-cache-max-size 8GB \
  --max-concurrent-requests 4 \
  --sse-keepalive-mode off \
  > /tmp/omlx-server.log 2>&1 &
```

### Settings Reference (`~/.omlx/settings.json`)

```json
{
  "server": {
    "host": "127.0.0.1",
    "port": 1234,
    "sse_keepalive_mode": "off",
    "burst_decode_mode": "light",
    "preserve_mid_system_cache": true
  },
  "memory": {
    "prefill_memory_guard": false,
    "memory_guard_tier": "custom",
    "memory_guard_custom_ceiling_gb": 55.0
  },
  "scheduler": {
    "max_concurrent_requests": 4,
    "chunked_prefill": true
  },
  "cache": {
    "enabled": true,
    "hot_cache_only": true,
    "ssd_cache_dir": "/Volumes/SCRATCH_NVM/omlx-cache",
    "hot_cache_max_size": "8GB"
  },
  "sampling": {
    "max_context_window": 98304,
    "max_tokens": 32768
  },
  "integrations": {
    "hermes_model": "Qwen3.6-35B-A3B-oQ4"
  }
}
```

## Key Commands

```bash
# Check server is running
curl http://127.0.0.1:1234/v1/models

# Restart server
kill $(pgrep -f "omlx serve") && nohup ... &

# View server log
tail -f /tmp/omlx-server.log

# Check full log
tail -f /Volumes/SCRATCH_NVM/omlx/logs/server.log
```

## GitHub (Optional)

If you ever set up a GitHub token with `public_repo` scope,
push this entire Warp_Core directory to a repo called `omlx-working-state`:

```bash
cd /path/to/Warp_Core
git init
git add .
git commit -m "oMLX working state snapshot — June 16, 2026"
gh repo create omlx-working-state --public --push --source=.
```

## Golden Rule

**Never delete `/tmp/omlx`** unless you've recreated the server from bootstrap first.
The `.venv` is what makes the server run correctly.
The app bundle is just the menubar icon and the Metal binary — the brains are in the venv.
