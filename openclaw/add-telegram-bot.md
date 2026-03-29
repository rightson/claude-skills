Add a new OpenClaw Telegram bot secured with macOS Keychain.

Usage: /add-telegram-bot <account-name>

## Required input

Ask the user for:
1. **Account name** — OpenClaw account ID (e.g. `mybot2`). Use $ARGUMENTS if provided.
2. **Bot token** — The user must store this in Keychain themselves. Do NOT ask them to paste the token.

## Steps

Use the account name as `<name>` below. Do NOT execute the Keychain storage step — only print it for the user.

### Step 1: Print Keychain instruction for the user

Tell the user to run:
```
security add-generic-password -a openclaw -s openclaw-telegram-<name> -w "BOT_TOKEN"
```
Wait for them to confirm before proceeding.

### Step 2: Create wrapper script

Write the file `~/.openclaw/scripts/keychain-telegram-<name>.sh`:
```bash
#!/bin/bash
TOKEN=$(/usr/bin/security find-generic-password -a openclaw -s openclaw-telegram-<name> -w)
printf '{"protocolVersion":1,"values":{"botToken":"%s"}}' "$TOKEN"
```
Then `chmod 700` it.

### Step 3: Create exec provider

```
openclaw config set secrets.providers.telegram-<name> \
  --provider-source exec \
  --provider-command <absolute-path-to-script>
```

### Step 4: Add channel account

```
openclaw channels add --channel telegram --account <name> --token PLACEHOLDER
```

### Step 5: Replace token with SecretRef

```
openclaw config set channels.telegram.accounts.<name>.botToken \
  --ref-source exec \
  --ref-provider telegram-<name> \
  --ref-id botToken
```

### Step 6: Set security policy

```
openclaw config set channels.telegram.accounts.<name>.dmPolicy allowlist
openclaw config set channels.telegram.accounts.<name>.groupPolicy disabled
```

Ask the user which Telegram user IDs to allow, then:
```
openclaw config set channels.telegram.accounts.<name>.allowFrom '["ID1","ID2"]'
```

Tip: to find a user's Telegram ID, tell them to message `@userinfobot` on Telegram.

### Step 7: Restart gateway

```
openclaw gateway restart
```

### Step 8: Verify

```
openclaw config get channels.telegram.accounts.<name>
openclaw channels status --probe
```

Confirm:
- botToken is a SecretRef object (not plaintext)
- dmPolicy is `allowlist`
- groupPolicy is `disabled`
- channel status shows `works`
