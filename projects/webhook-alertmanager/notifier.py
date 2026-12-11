"""Optional Slack-compatible webhook notification delivery."""

import json
import logging
import os
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

logger = logging.getLogger(__name__)


def send_notification(alert: dict) -> bool:
    """Send one alert to NOTIFICATION_WEBHOOK_URL, or log when unset.

    The endpoint should accept Slack-compatible JSON with a ``text`` field.
    Returns False when notifications are intentionally disabled.
    """
    webhook_url = os.environ.get("NOTIFICATION_WEBHOOK_URL", "").strip()
    if not webhook_url:
        logger.info(
            "Notification disabled; alert stored (team=%s, severity=%s, alert=%s)",
            alert["team"],
            alert["severity"],
            alert["alertname"],
        )
        return False

    summary = alert.get("summary", "(no summary)")
    description = alert.get("description", "(no description)")
    message = (
        f"[{alert['severity'].upper()}] {alert['alertname']} "
        f"(team: {alert['team']})\n{summary}\n{description}"
    )
    body = json.dumps({"text": message}).encode("utf-8")
    request = Request(
        webhook_url,
        data=body,
        headers={"Content-Type": "application/json"},
        method="POST",
    )

    try:
        with urlopen(request, timeout=float(os.environ.get("NOTIFICATION_TIMEOUT", "5"))) as response:
            if not 200 <= response.status < 300:
                raise RuntimeError(f"notification endpoint returned HTTP {response.status}")
    except (HTTPError, URLError, TimeoutError, ValueError) as exc:
        raise RuntimeError("notification delivery failed") from exc

    logger.info("Notification sent for alert %s", alert["alertname"])
    return True