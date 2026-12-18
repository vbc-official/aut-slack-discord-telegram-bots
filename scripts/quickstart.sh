#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="239"
SKILL_SLUG="aut-slack-discord-telegram-bots"
REPO_URL="https://github.com/vbc-official/aut-slack-discord-telegram-bots.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Target Platform(s)" "Slack (Bolt / Events API / Incoming Webhook), Discord (Interactions / Bot API), or Telegram (Bot API webhook/long-polling)."
  printf '  - %s: %s\n' "Bot Capabilities" "Outbound-only alerts, slash commands, interactive buttons/modals, and required user/role permissions."
  printf '  - %s: %s\n' "Runtime & Hosting" "Node.js/Python service, serverless function (Cloudflare Workers, AWS Lambda), or local polling daemon."
  printf '  - %s: %s\n' "Secrets & Allowlists" "Environment variable names for signing secrets/bot tokens and authorized channel or user IDs."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Signature-verified webhook handler or authenticated polling bot."
  printf '%s\n' "2. [ ] Fast-ACK (< 3s) + async follow-up pattern for slash commands."
  printf '%s\n' "3. [ ] User/channel allowlist check and mention-safe message truncation."
  printf '%s\n' "4. [ ] Verified `429` retry handling and staging channel test run."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Verify Signatures and Replay Windows"
  printf '   - %s\n' "Validate raw request body signatures using constant-time comparison (`crypto.timingSafeEqual` / `hmac.compare_digest`)."
  printf '   - %s\n' "For Slack, reject requests whose `X-Slack-Request-Timestamp` is older than 5 minutes to prevent replay attacks."
  printf '%s\n' "2. Implement Fast-ACK and Async Worker Pattern"
  printf '   - %s\n' "Return immediate `200 OK` (or Discord type-5 `DEFERRED_CHANNEL_MESSAGE_WITH_SOURCE`) within 1-2 seconds."
  printf '   - %s\n' "Dispatch heavy queries or external API calls asynchronously and post the final result to `response_url` or `editOriginal`."
  printf '%s\n' "3. Enforce RBAC and Input Sanitization"
  printf '   - %s\n' "Check `user_id` / `role_ids` / `chat_id` against an explicit allowlist for any state-changing command."
  printf '   - %s\n' "Escape user-supplied strings in MarkdownV2 (Telegram) or mrkdwn/mentions (`<!here>`, `@everyone`) to prevent mention-spam."
  printf '%s\n' "4. Format Rich Messages with Length Guards"
  printf '   - %s\n' "Use Slack Block Kit, Discord Embeds, or Telegram MarkdownV2/HTML with consistent severity colors and deep links."
  printf '   - %s\n' "Truncate stack traces or logs to platform limits (e.g., Slack 3000-char block limit, Discord 2000-char message / 4096-char embed limit)."
  printf '%s\n' "5. Handle Rate Limits and Test End-to-End"
  printf '   - %s\n' "Honor `429` `Retry-After` headers when broadcasting alerts; batch rapid events into a single digest message."
  printf '   - %s\n' "Test signature rejection, invalid command args, and happy-path async follow-up in a staging channel."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Slack 3-second rule: Slack marks a slash command as `operation_timeout` if HTTP 200 is not returned within 3,000 ms."
  printf '  * %s\n' "Telegram MarkdownV2 escaping: characters `_*[]()~`>#+-=|{}.!` must be backslash-escaped outside code blocks."
  printf '  * %s\n' "Safe mention guard: strip or neutralize `@everyone`, `@here`, and `<!channel>` from untrusted alert text."
  printf '  * %s\n' "Secret hygiene: never commit `SLACK_BOT_TOKEN`, `DISCORD_TOKEN`, or webhook URLs to Git; load exclusively from env vars."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
