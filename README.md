# pi-config

Custom pi setup for accessing a remote Mac model (Qwen4 via llama.cpp) — no endpoint hardcoded. Paste your endpoint at login.

## Quick start

```sh
# macOS / Linux
sh -c "$(curl -fsSL https://raw.githubusercontent.com/umminuriddingreen/pi-config/main/login.sh)"

# Windows
powershell -c "irm https://raw.githubusercontent.com/umminuriddingreen/pi-config/main/login.ps1 | iex"
```

Or clone and run `./login.sh` / `./login.ps1`.

## What it does

1. Installs pi if missing (`pi.dev/install.sh`)
2. Asks you to **paste your model endpoint URL** (e.g. `http://100.x.x.x:13333/v1`)
3. Verifies the endpoint answers `/v1/models`
4. Writes `~/.pi/agent/models.json` (backs up existing to `.bak`)
5. Done — start pi, select the Qwen4 model

## Notes

- Endpoint is NEVER stored in this repo — it lives only in your local `models.json`
- Existing `models.json` is backed up before overwrite
- Re-run login anytime to switch endpoints