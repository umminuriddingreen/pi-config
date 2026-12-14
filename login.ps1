# pi-config login (Windows): paste endpoint, get pi + model config.
$ErrorActionPreference = "Stop"
$PiDir = Join-Path $env:USERPROFILE ".pi\agent"

if (-not (Get-Command pi -ErrorAction SilentlyContinue)) {
    powershell -c "irm https://pi.dev/install.ps1 | iex"
}

$Url = Read-Host "Paste model endpoint URL (e.g. http://100.x.x.x:13333/v1)"
$Url = $Url.TrimEnd('/')
if (-not $Url) { Write-Host "empty URL, abort"; exit 1 }

Write-Host "Verifying $Url/models ..."
try { $m = Invoke-RestMethod -TimeoutSec 5 "$Url/models" } catch { Write-Host "endpoint unreachable"; exit 1 }
$Model = $m.data[0].id; if (-not $Model) { $Model = "qwen4-remote" }

New-Item -ItemType Directory -Force -Path $PiDir | Out-Null
$ModelsPath = Join-Path $PiDir "models.json"
if (Test-Path $ModelsPath) { Copy-Item $ModelsPath "$ModelsPath.bak" -Force }

@"
{
 "providers": {
  "remote-mac": {
   "api": "openai-completions",
   "apiKey": "none",
   "baseUrl": "$Url",
   "compat": { "supportsDeveloperRole": false, "supportsReasoningEffort": true, "thinkingFormat": "openai" },
   "models": [
    { "id": "$Model", "name": "Remote Mac Model", "contextWindow": 1048576, "input": ["text", "image"], "maxTokens": 16384, "reasoning": true }
   ]
  }
 }
}
"@ | Set-Content -Encoding utf8 $ModelsPath

Write-Host "OK: pi configured -> $Url (model: $Model)"