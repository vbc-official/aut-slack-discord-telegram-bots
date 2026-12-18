# Building Alerting and Slash-Command Bots for Slack, Discord, and Telegram (Xây dựng Bot cảnh báo và lệnh Slash cho Slack, Discord và Telegram)

> **Category / Danh mục:** Workflow Automation & Scripting | **Repository:** `vbc-official/aut-slack-discord-telegram-bots` | **License:** MIT

- **EN:** Builds secure, rate-limit-aware alerting and slash-command bots for Slack, Discord, and Telegram with webhook signature verification, fast 3-second ACKs, and structured message formatting.
- **VI:** **Xây dựng Bot cảnh báo và lệnh Slash cho Slack, Discord và Telegram** - Phát triển bot cảnh báo và slash-command bảo mật cho Slack, Discord và Telegram có xác minh chữ ký webhook, phản hồi ACK dưới 3 giây, kiểm soát rate-limit và định dạng tin nhắn chuẩn.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Building Alerting and Slash-Command Bots for Slack, Discord, and Telegram** (**Xây dựng Bot cảnh báo và lệnh Slash cho Slack, Discord và Telegram**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Sending structured deployment, CI/CD, cron, or incident alerts to Slack, Discord, or Telegram channels.
- Building interactive slash commands (`/status`, `/deploy`, `/lookup`) with RBAC allowlists and audit logs.
- Fixing bot timeouts caused by doing slow database or API work before acknowledging a Slack/Discord interaction.
- Replacing legacy unverified webhooks with signed app endpoints or bot tokens.

**Sample Prompts (EN / VI):**
- *"Use `aut-slack-discord-telegram-bots` to execute Building Alerting and Slash-Command Bots for Slack, Discord, and Telegram for my current project."*
- *"Áp dụng skill `aut-slack-discord-telegram-bots` (Xây dựng Bot cảnh báo và lệnh Slash cho Slack, Discord và Telegram) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Building Alerting and Slash-Command Bots for Slack, Discord, and Telegram."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Verify cryptographic request signatures (`X-Slack-Signature` HMAC-SHA256, Discord Ed25519, or Telegram secret token) on every incoming webhook.
- Acknowledge slash commands within platform deadlines (3 seconds for Slack/Discord) and post full results asynchronously via `response_url` or follow-up message.
- Enforce channel/user allowlists before executing privileged bot commands.
- Respect per-channel rate limits and truncate oversized payloads cleanly so messages never fail with `400 Bad Request`.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Target Platform(s)** | Slack (Bolt / Events API / Incoming Webhook), Discord (Interactions / Bot API), or Telegram (Bot API webhook/long-polling). |
| **Bot Capabilities** | Outbound-only alerts, slash commands, interactive buttons/modals, and required user/role permissions. |
| **Runtime & Hosting** | Node.js/Python service, serverless function (Cloudflare Workers, AWS Lambda), or local polling daemon. |
| **Secrets & Allowlists** | Environment variable names for signing secrets/bot tokens and authorized channel or user IDs. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Target Platform(s)": "<Slack (Bolt / Events API / Incoming Webhook), Di>",
  "Bot Capabilities": "<Outbound-only alerts, slash commands, interactiv>",
  "Runtime & Hosting": "<Node.js/Python service, serverless function (Clo>",
  "Secrets & Allowlists": "<Environment variable names for signing secrets/b>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Verify Signatures and Replay Windows
  - Validate raw request body signatures using constant-time comparison (`crypto.timingSafeEqual` / `hmac.compare_digest`).
  - For Slack, reject requests whose `X-Slack-Request-Timestamp` is older than 5 minutes to prevent replay attacks.

### Step 2: Implement Fast-ACK and Async Worker Pattern
  - Return immediate `200 OK` (or Discord type-5 `DEFERRED_CHANNEL_MESSAGE_WITH_SOURCE`) within 1-2 seconds.
  - Dispatch heavy queries or external API calls asynchronously and post the final result to `response_url` or `editOriginal`.

### Step 3: Enforce RBAC and Input Sanitization
  - Check `user_id` / `role_ids` / `chat_id` against an explicit allowlist for any state-changing command.
  - Escape user-supplied strings in MarkdownV2 (Telegram) or mrkdwn/mentions (`<!here>`, `@everyone`) to prevent mention-spam.

### Step 4: Format Rich Messages with Length Guards
  - Use Slack Block Kit, Discord Embeds, or Telegram MarkdownV2/HTML with consistent severity colors and deep links.
  - Truncate stack traces or logs to platform limits (e.g., Slack 3000-char block limit, Discord 2000-char message / 4096-char embed limit).

### Step 5: Handle Rate Limits and Test End-to-End
  - Honor `429` `Retry-After` headers when broadcasting alerts; batch rapid events into a single digest message.
  - Test signature rejection, invalid command args, and happy-path async follow-up in a staging channel.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Slack 3-second rule: Slack marks a slash command as `operation_timeout` if HTTP 200 is not returned within 3,000 ms.
- Telegram MarkdownV2 escaping: characters `_*[]()~`>#+-=|{}.!` must be backslash-escaped outside code blocks.
- Safe mention guard: strip or neutralize `@everyone`, `@here`, and `<!channel>` from untrusted alert text.
- Secret hygiene: never commit `SLACK_BOT_TOKEN`, `DISCORD_TOKEN`, or webhook URLs to Git; load exclusively from env vars.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Parsing JSON before verifying the raw request body signature, breaking HMAC verification due to key-order/whitespace changes.
- [!] Sending unescaped `<` or `_` characters to Telegram MarkdownV2, causing silent `400 Bad Request` alert drops.
- [!] Firing 100 individual alert webhooks in a tight loop during an outage, getting the bot rate-limited when visibility is needed most.

### Verification Checklist
- [ ] Signature-verified webhook handler or authenticated polling bot.
- [ ] Fast-ACK (< 3s) + async follow-up pattern for slash commands.
- [ ] User/channel allowlist check and mention-safe message truncation.
- [ ] Verified `429` retry handling and staging channel test run.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/aut-slack-discord-telegram-bots.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\aut-slack-discord-telegram-bots` (Windows) or `~/.gemini/config/plugins/aut-slack-discord-telegram-bots` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/aut-slack-discord-telegram-bots/` into `.agents/skills/aut-slack-discord-telegram-bots` or `.claude/skills/aut-slack-discord-telegram-bots`.

### Repository Layout / Cấu trúc tệp
```text
aut-slack-discord-telegram-bots/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/aut-slack-discord-telegram-bots/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
