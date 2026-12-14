#!/bin/sh
# pi-config login: paste endpoint, get pi + model config. No endpoint stored in repo.
set -eu
REPO="https://raw.githubusercontent.com/umminuriddingreen/pi-config/main"
PI_DIR="$HOME/.pi/agent"

command -v pi >/dev/null 2>&1 || curl -fsSL https://pi.dev/install.sh | sh

printf "Paste model endpoint URL (e.g. http://100.x.x.x:13333/v1): "
read -r URL
URL="${URL%/}"
[ -n "$URL" ] || { echo "empty URL, abort"; exit 1; }

echo "Verifying $URL/models ..."
curl -fsS -m 5 "$URL/models" >/dev/null || { echo "endpoint unreachable"; exit 1; }

MODEL="unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_M"

mkdir -p "$PI_DIR"
[ -f "$PI_DIR/models.json" ] && cp "$PI_DIR/models.json" "$PI_DIR/models.json.bak"

cat > "$PI_DIR/models.json" <<EOF
{
 "providers": {
  "remote-mac": {
   "api": "openai-completions",
   "apiKey": "none",
   "baseUrl": "$URL",
   "compat": { "supportsDeveloperRole": false, "supportsReasoningEffort": true, "thinkingFormat": "openai" },
   "models": [
    { "id": "$MODEL", "name": "Qwen4 35B-A3B Q4 (Splash Mac)", "contextWindow": 1048576, "input": ["text", "image"], "maxTokens": 16384, "reasoning": true, "thinkingLevelMap": { "minimal": null, "low": "low", "medium": null, "high": "high", "xhigh": "xhigh" } }
   ]
  }
 }
}
EOF

echo "OK: pi configured -> $URL (model: $MODEL)"
echo "Start pi and pick the remote model."