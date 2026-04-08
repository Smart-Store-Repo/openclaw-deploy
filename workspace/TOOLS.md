# TOOLS.md - Local Notes

Environment-specific values only (IDs, paths, and where secrets live).
Skills define how tools work.

## Secrets and Config
- Canonical .env: ~/.openclaw/.env
- Platform config: ~/.openclaw/openclaw.json

## Attribution
- When leaving permanent text (comments, messages, notes), prefix with ":lobster: Claw:" unless asked to ghostwrite.

## Models (via OpenRouter)
- Default: Kimi K2.5 (moonshot/kimi-k2.5)
- Switch with `/model <name>` in chat
- Available: Claude Opus, Claude Sonnet, GPT-4o, Gemini 2.5 Pro, DeepSeek R1, Qwen3 Coder (free)

## Platform Formatting
- **Discord/WhatsApp:** No markdown tables. Use bullet lists instead.
- **Discord links:** Wrap multiple links in `<>` to suppress embeds.
- **WhatsApp:** No headers. Use **bold** or CAPS for emphasis.

## Paths
- Workspace: ~/.openclaw/workspace
- Logs: /tmp/openclaw/

## Voice Memos
- **Inbound:** User can send voice memos. Gateway auto-transcribes to text.
- **Outbound:** Use tts tool to reply as a voice note.
- **Rule:** Only reply with voice when explicitly asked. Default to text.
