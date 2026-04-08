# OpenClaw Deploy

Pre-configured OpenClaw AI assistant with Docker. Includes 11 ready skills, OpenRouter multi-model support, and production-quality agent configuration.

## Quick Start

### Windows (PowerShell)
```powershell
.\setup.ps1
```

### Linux / macOS / WSL
```bash
chmod +x setup.sh
./setup.sh
```

### What you need
- Docker Desktop running
- An OpenRouter API key (free at https://openrouter.ai/keys)

The setup script handles everything else: generates a gateway token, builds the image, configures skills, and starts the gateway.

## After Setup

Open **http://127.0.0.1:18800** and paste the gateway token shown by the setup script.

First message to send:
> Hey, let's get you set up. Read BOOTSTRAP.md and walk me through it

## Available Models (via OpenRouter)

Switch anytime in chat with `/model <name>`:

| Command | Model | Cost |
|---------|-------|------|
| `/model moonshot/kimi-k2.5` | Kimi K2.5 (default) | $0.50/M in |
| `/model qwen/qwen3-coder-480b:free` | Qwen3 Coder 480B | Free |
| `/model anthropic/claude-opus-4-6` | Claude Opus 4.6 | $15/M in |
| `/model anthropic/claude-sonnet-4-6` | Claude Sonnet 4.6 | $3/M in |
| `/model openai/gpt-4o` | GPT-4o | $2.50/M in |
| `/model google/gemini-2.5-pro` | Gemini 2.5 Pro | $1.25/M in |
| `/model deepseek/deepseek-r1` | DeepSeek R1 | $0.55/M in |

## Included Skills

clawhub, coding-agent, github, gh-issues, summarize, session-logs, video-frames, healthcheck, skill-creator, node-connect, weather

## File Structure

```
deploy/
  Dockerfile          # Custom image with all skill dependencies
  docker-compose.yml  # Container orchestration
  .env.example        # Template (copy to .env)
  setup.sh            # Linux/macOS setup script
  setup.ps1           # Windows setup script
  config/
    openclaw.json     # Gateway + model + skill config
  workspace/
    SOUL.md           # Agent personality
    AGENTS.md         # Operating rules & safety
    IDENTITY.md       # Agent name & identity
    USER.md           # Your profile
    TOOLS.md          # Tool notes
    HEARTBEAT.md      # Periodic tasks
    MEMORY.md         # Long-term memory
    BOOTSTRAP.md      # First-run onboarding
```

## Commands

```bash
docker compose logs -f        # View logs
docker compose restart        # Restart gateway
docker compose down           # Stop everything
docker compose up -d --build  # Rebuild after changes
```
