# Reconstruction — Working oMLX State (before 17:49 CEST, June 16)

## The Actual Running Server (found via SQLite DB)

### 1. Virtual Environment (the actual running server)
- **Path:** `/tmp/omlx/.venv` inside the source tree
- **Python:** Created from Homebrew Python 3.14
- **omlx install:** `pip install -e /tmp/omlx` inside the venv
- **Start command (first, 11:51 CEST June 15):**
  ```
  nohup /tmp/omlx/.venv/bin/omlx serve \
    --model-dir /Volumes/SCRATCH_NVM/omlx/models \
    --port 1234 --host 127.0.0.1 \
    --memory-guard custom --memory-guard-gb 55 \
    --paged-ssd-cache-dir /Volumes/SCRATCH_NVM/omlx-cache \
    --hot-cache-max-size 8GB \
    --max-concurrent-requests 4 \
    --log-dir /Volumes/SCRATCH_NVM/omlx/logs \
    > /tmp/omlx-server.log 2>&1 &
  ```
- **Refined restart (20:47 CEST June 15):**
  ```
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

### 2. App Bundle (menubar icon + binary + runtime)
- **Path:** `/Applications/oMLX.app`
- **Version:** rc2 DMG, commit `991f328` (`chore: bump version to 0.4.4rc2`)
- **Provides:** `omlx-cli` binary, bundled Python 3.11, MLX Metal framework
- **Key insight:** The app bundle's Python was **NOT** used for inference. The `.venv`'s Python (3.14) was the runtime.

### 3. Commit Chain
```
3f89329 (source build at /tmp/omlx — 14h smooth run)
    ↓ 1 commit — version bump only (zero code diff)
991f328 (rc2 DMG tag — app bundle)
    ↓ 7 commits — scheduler rewrite, enforcer fix, cache cap
ea32d8c (v0.4.4 stable — never worked)
```

## Timeline from SQLite DB

| Time | Event |
|------|-------|
| Mon Jun 15 11:51 CEST | First `nohup /tmp/omlx/.venv/bin/omlx serve` — 14h smooth run starts |
| Mon Jun 15 20:47 CEST | `kill 3941` + restart with refined flags |
| Tue Jun 16 03:57 CEST | `lsof -p 54542` / `vmmap` check (during smooth run) |
| Tue Jun 16 ~17:49 CEST | Inflection point — "check the new release of stable omlx 4.4" |
| Tue Jun 16 18:39 CEST | "what i want is: a. upgrade to 4.4" |
| Tue Jun 16 18:57 CEST | 7 files copied from stable into app bundle |
| Tue Jun 16 ~19:36 CEST | Stable DMG installed → crashed (code signing) |
| Tue Jun 16 ~20:05 CEST | Reverted to rc2 DMG (`rm -rf && cp -R`) |
| Tue Jun 16 later | `/tmp/omlx` cleaned up — **.venv deleted** |

## Settings (`~/.omlx/settings.json`)
```
prefill_memory_guard: false
memory_guard_tier: custom
memory_guard_custom_ceiling_gb: 55.0
chunked_prefill: true
hot_cache_only: true   (was fine even when true — early morning hours)
hot_cache_max_size: 8GB
burst_decode_mode: light
max_context_window: 98304
sse_keepalive_mode: off
```

## Key Insight
The server ran from `/tmp/omlx/.venv/bin/omlx` — **NOT** from the app bundle and **NOT** from `~/.omlx/bin/omlx`. The app bundle's `omlx-cli` was never the server entry point. When `/tmp/omlx` was cleaned up, the `.venv` was deleted, switching the server from venv Python 3.14 to bundled Python 3.11 — which could have different package versions, different MLX loading behavior, and different Metal bindings.

## Current State (after reconstruction)
- `/tmp/omlx` repo at commit `3f89329` ✓
- `/tmp/omlx/.venv` recreated with `pip install -e /tmp/omlx` ✓
- Server running at PID 88244 on port 1234 ✓
- Settings match original ✓
- App bundle still rc2 DMG ✓

## To Verify
- [ ] Server responds to API calls
- [ ] Model loads and generates
- [ ] Memory guard ceiling is correct
- [ ] warm cache restored (if needed)
