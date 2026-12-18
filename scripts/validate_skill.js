#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "239",
  "slug": "aut-slack-discord-telegram-bots",
  "title": "Building Alerting and Slash-Command Bots for Slack, Discord, and Telegram",
  "description": "Builds secure, rate-limit-aware alerting and slash-command bots for Slack, Discord, and Telegram with webhook signature verification, fast 3-second ACKs, and structured message formatting.",
  "category": "Workflow Automation & Scripting",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Target Platform(s)",
      "detail": "Slack (Bolt / Events API / Incoming Webhook), Discord (Interactions / Bot API), or Telegram (Bot API webhook/long-polling)."
    },
    {
      "field": "Bot Capabilities",
      "detail": "Outbound-only alerts, slash commands, interactive buttons/modals, and required user/role permissions."
    },
    {
      "field": "Runtime & Hosting",
      "detail": "Node.js/Python service, serverless function (Cloudflare Workers, AWS Lambda), or local polling daemon."
    },
    {
      "field": "Secrets & Allowlists",
      "detail": "Environment variable names for signing secrets/bot tokens and authorized channel or user IDs."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Verify Signatures and Replay Windows",
      "actions": [
        "Validate raw request body signatures using constant-time comparison (`crypto.timingSafeEqual` / `hmac.compare_digest`).",
        "For Slack, reject requests whose `X-Slack-Request-Timestamp` is older than 5 minutes to prevent replay attacks."
      ]
    },
    {
      "stepTitle": "Implement Fast-ACK and Async Worker Pattern",
      "actions": [
        "Return immediate `200 OK` (or Discord type-5 `DEFERRED_CHANNEL_MESSAGE_WITH_SOURCE`) within 1-2 seconds.",
        "Dispatch heavy queries or external API calls asynchronously and post the final result to `response_url` or `editOriginal`."
      ]
    },
    {
      "stepTitle": "Enforce RBAC and Input Sanitization",
      "actions": [
        "Check `user_id` / `role_ids` / `chat_id` against an explicit allowlist for any state-changing command.",
        "Escape user-supplied strings in MarkdownV2 (Telegram) or mrkdwn/mentions (`<!here>`, `@everyone`) to prevent mention-spam."
      ]
    },
    {
      "stepTitle": "Format Rich Messages with Length Guards",
      "actions": [
        "Use Slack Block Kit, Discord Embeds, or Telegram MarkdownV2/HTML with consistent severity colors and deep links.",
        "Truncate stack traces or logs to platform limits (e.g., Slack 3000-char block limit, Discord 2000-char message / 4096-char embed limit)."
      ]
    },
    {
      "stepTitle": "Handle Rate Limits and Test End-to-End",
      "actions": [
        "Honor `429` `Retry-After` headers when broadcasting alerts; batch rapid events into a single digest message.",
        "Test signature rejection, invalid command args, and happy-path async follow-up in a staging channel."
      ]
    }
  ],
  "rules": [
    "Slack 3-second rule: Slack marks a slash command as `operation_timeout` if HTTP 200 is not returned within 3,000 ms.",
    "Telegram MarkdownV2 escaping: characters `_*[]()~`>#+-=|{}.!` must be backslash-escaped outside code blocks.",
    "Safe mention guard: strip or neutralize `@everyone`, `@here`, and `<!channel>` from untrusted alert text.",
    "Secret hygiene: never commit `SLACK_BOT_TOKEN`, `DISCORD_TOKEN`, or webhook URLs to Git; load exclusively from env vars."
  ],
  "pitfalls": [
    "Parsing JSON before verifying the raw request body signature, breaking HMAC verification due to key-order/whitespace changes.",
    "Sending unescaped `<` or `_` characters to Telegram MarkdownV2, causing silent `400 Bad Request` alert drops.",
    "Firing 100 individual alert webhooks in a tight loop during an outage, getting the bot rate-limited when visibility is needed most."
  ],
  "checklist": [
    "Signature-verified webhook handler or authenticated polling bot.",
    "Fast-ACK (< 3s) + async follow-up pattern for slash commands.",
    "User/channel allowlist check and mention-safe message truncation.",
    "Verified `429` retry handling and staging channel test run."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
