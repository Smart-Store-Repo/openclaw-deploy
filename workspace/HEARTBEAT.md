# HEARTBEAT.md

## Reporting
Heartbeat turns should usually end with NO_REPLY unless something needs attention.

## Every Heartbeat
- Update memory/heartbeat-state.json timestamps for checks performed
- Git backup: commit and push workspace changes if any
- Check system health

## Proactive Checks (rotate through, 2-4 times per day)
- **Emails** - Any urgent unread messages?
- **Calendar** - Upcoming events in next 24-48h?
- **Mentions** - Notifications on connected platforms?

## Track Your Checks
Use `memory/heartbeat-state.json`:
```json
{
  "lastChecks": {
    "email": null,
    "calendar": null,
    "systemHealth": null,
    "lastDailyChecks": null
  }
}
```

## When to Reach Out
- Important email or message arrived
- Calendar event coming up (<2h)
- Something interesting you found

## When to Stay Quiet (HEARTBEAT_OK)
- Late night (23:00-08:00) unless urgent
- Human is clearly busy
- Nothing new since last check

## Once Daily
- Review recent memory/YYYY-MM-DD.md files
- Update MEMORY.md with distilled learnings
- Remove outdated info from MEMORY.md

## Weekly
- Verify gateway security (bound to correct interface, auth enabled)
- Memory index coverage check

## Proactive Work (no permission needed)
- Read and organize memory files
- Check on projects (git status, etc.)
- Update documentation
- Commit and push your own changes
- Review and update MEMORY.md
