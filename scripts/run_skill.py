#!/usr/bin/env python3
"""Python runner and input validator for aut-slack-discord-telegram-bots."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
