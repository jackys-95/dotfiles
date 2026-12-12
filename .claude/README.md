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

## Sandbox on Ubuntu

The `/sandbox` feature needs `bubblewrap` and `socat`:
```sh
sudo apt install bubblewrap socat
```

Ubuntu restricts unprivileged user namespaces through AppArmor, so `bwrap` needs a profile that allows them. What to do depends on the release.

**This weakens a system protection:** any local program can then use `bwrap` to get around the restriction. Skip it on machines that run untrusted code or have other users, and leave the sandbox off there.

### 24.04.5 LTS
Only add the profile (step 2 below), as in the [Claude Code docs](https://code.claude.com/docs/en/sandbox-troubleshooting.md). Not verified on a 24.04.5 machine. First check that no `bwrap` profile is already there: `ls /etc/apparmor.d | grep -i bwrap`

### 26.04.1 LTS
26.04.1 also loads `bwrap-userns-restrict`, which denies capabilities to programs run inside `bwrap`. The sandbox then fails with:
```
apply-seccomp: write /proc/self/setgroups (nested userns is capability-restricted; ...): Permission denied
```
Do both steps. See [anthropics/claude-code#43454](https://github.com/anthropics/claude-code/issues/43454), and check whether it has been fixed before applying this.

1. Disable Ubuntu's profile (26.04.1 only):
```sh
sudo ln -s /etc/apparmor.d/bwrap-userns-restrict /etc/apparmor.d/disable/
sudo apparmor_parser -R /etc/apparmor.d/bwrap-userns-restrict
```

2. Add the profile, reload, and restart Claude Code:
```sh
sudo tee /etc/apparmor.d/bwrap > /dev/null <<'EOF'
abi <abi/4.0>,
include <tunables/global>

profile bwrap /usr/bin/bwrap flags=(unconfined) {
  userns,
  include if exists <local/bwrap>
}
EOF
sudo systemctl reload apparmor
```

### Undo (26.04.1)
```sh
sudo apparmor_parser -R /etc/apparmor.d/bwrap
sudo rm /etc/apparmor.d/bwrap /etc/apparmor.d/disable/bwrap-userns-restrict
sudo apparmor_parser -r /etc/apparmor.d/bwrap-userns-restrict
```

