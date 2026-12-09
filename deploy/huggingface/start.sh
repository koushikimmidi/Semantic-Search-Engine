#!/usr/bin/env bash
# Starts the local LLM server, then the web app on port 7860.
set -euo pipefail

ollama serve > /tmp/ollama.log 2>&1 &

for _ in $(seq 1 60); do
    if curl -sf http://127.0.0.1:11434/api/tags > /dev/null; then
        break
    fi
    sleep 1
done

exec python -m uvicorn backend.api.standalone:app --host 0.0.0.0 --port "${PORT:-7860}" --proxy-headers
