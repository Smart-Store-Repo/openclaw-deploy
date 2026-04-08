#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "========================================"
echo "  OpenClaw Setup"
echo "========================================"
echo ""

# Check Docker
if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: Docker is not installed. Install Docker Desktop first."
  exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "ERROR: Docker Compose not available."
  exit 1
fi
echo "[OK] Docker is available"

# Create .env if missing
if [ ! -f .env ]; then
  cp .env.example .env
  echo "[OK] Created .env from .env.example"
else
  echo "[OK] .env already exists"
fi

# Generate gateway token if empty
CURRENT_TOKEN=$(grep '^OPENCLAW_GATEWAY_TOKEN=' .env | cut -d= -f2-)
if [ -z "$CURRENT_TOKEN" ]; then
  if command -v openssl >/dev/null 2>&1; then
    TOKEN=$(openssl rand -hex 32)
  elif command -v python3 >/dev/null 2>&1; then
    TOKEN=$(python3 -c "import secrets; print(secrets.token_hex(32))")
  elif command -v python >/dev/null 2>&1; then
    TOKEN=$(python -c "import secrets; print(secrets.token_hex(32))")
  else
    echo "ERROR: Cannot generate token. Install openssl or python3."
    exit 1
  fi
  sed -i "s/^OPENCLAW_GATEWAY_TOKEN=.*/OPENCLAW_GATEWAY_TOKEN=$TOKEN/" .env
  echo "[OK] Generated gateway token"
else
  TOKEN="$CURRENT_TOKEN"
  echo "[OK] Gateway token already set"
fi

# Prompt for OpenRouter API key if empty
CURRENT_KEY=$(grep '^OPENROUTER_API_KEY=' .env | cut -d= -f2-)
if [ -z "$CURRENT_KEY" ]; then
  echo ""
  echo "You need an OpenRouter API key."
  echo "Get one free at: https://openrouter.ai/keys"
  echo ""
  read -rp "Paste your OpenRouter API key: " API_KEY
  if [ -z "$API_KEY" ]; then
    echo "ERROR: API key is required."
    exit 1
  fi
  sed -i "s/^OPENROUTER_API_KEY=.*/OPENROUTER_API_KEY=$API_KEY/" .env
  echo "[OK] API key saved"
else
  API_KEY="$CURRENT_KEY"
  echo "[OK] OpenRouter API key already set"
fi

# Inject secrets into config
echo ""
echo "Configuring OpenClaw..."

# Create config directories
mkdir -p config/identity config/agents/main/agent config/agents/main/sessions

# Update openclaw.json with actual values
sed -i "s|__GATEWAY_TOKEN__|$TOKEN|g" config/openclaw.json 2>/dev/null || true
sed -i "s|__OPENROUTER_API_KEY__|$API_KEY|g" config/openclaw.json 2>/dev/null || true

echo "[OK] Config updated"

# Build and start
echo ""
echo "Building Docker image (this may take a few minutes on first run)..."
docker compose build --quiet

echo ""
echo "Starting OpenClaw..."
docker compose up -d

echo ""
echo "Waiting for gateway to be ready..."
for i in $(seq 1 30); do
  if docker compose exec -T openclaw-gateway node -e "fetch('http://127.0.0.1:18789/healthz').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))" 2>/dev/null; then
    break
  fi
  sleep 1
done

PORT=$(grep '^OPENCLAW_PORT=' .env | cut -d= -f2-)
PORT="${PORT:-18800}"

echo ""
echo "========================================"
echo "  OpenClaw is running!"
echo "========================================"
echo ""
echo "  Dashboard:  http://127.0.0.1:$PORT"
echo "  Token:      $TOKEN"
echo ""
echo "  Paste the token in the Gateway-Token"
echo "  field and click Connect."
echo ""
echo "  To switch AI models in chat:"
echo "    /model moonshot/kimi-k2.5"
echo "    /model qwen/qwen3-coder-480b:free"
echo "    /model anthropic/claude-opus-4-6"
echo "    /model openai/gpt-4o"
echo "    /model deepseek/deepseek-r1"
echo ""
echo "  Commands:"
echo "    docker compose logs -f      # view logs"
echo "    docker compose restart      # restart"
echo "    docker compose down         # stop"
echo "========================================"
