#!/usr/bin/env bash
# Starts JupyterLab on 127.0.0.1:8888 with the token in .jupyter-token.
# Used by the Jupyter MCP server so Claude Code can interact with the
# live notebook kernel.
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ ! -f .jupyter-token ]]; then
  python3 -c "import secrets; print(secrets.token_hex(16))" > .jupyter-token
fi
TOKEN="$(cat .jupyter-token)"

# Kill any prior server on this port we own
pkill -f "jupyter-lab .* --port 8888" 2>/dev/null || true

uv run jupyter lab \
  --no-browser \
  --port 8888 \
  --ip 127.0.0.1 \
  --IdentityProvider.token "$TOKEN" \
  --ServerApp.disable_check_xsrf=True \
  > jupyter.log 2>&1 &

echo "JupyterLab starting on http://127.0.0.1:8888 (pid $!)"
echo "Token: $TOKEN"
echo "Logs:  jupyter.log"
