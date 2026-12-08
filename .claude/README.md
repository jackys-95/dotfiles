# Claude Code
Contains settings for Claude Code.

## Status line
Add this to `~/.claude/settings.json` after moving the statusline shell script to `~/.claude`:
```json
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline-command.sh",
    "refreshInterval": 5
  },
```

