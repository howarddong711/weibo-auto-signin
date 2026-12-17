#!/bin/sh
set -eu

RUN_AT="${RUN_AT:-06:00}"
COOKIE_FILE="${COOKIE_FILE:-/app/data/cookies.txt}"
RUN_ON_START="${RUN_ON_START:-false}"
SUMMARY_ONLY="${SUMMARY_ONLY:-false}"
umask 077

case "$RUN_AT" in
  [01][0-9]:[0-5][0-9]|2[0-3]:[0-5][0-9]) ;;
  *) echo "Invalid RUN_AT, expected HH:MM" >&2; exit 2 ;;
esac
case "$RUN_ON_START/$SUMMARY_ONLY" in
  true/true|true/false|false/true|false/false) ;;
  *) echo "RUN_ON_START and SUMMARY_ONLY must be true or false" >&2; exit 2 ;;
esac

run_checkin() {
  if [ ! -s "$COOKIE_FILE" ]; then
    echo "Login file missing or empty. Add data/cookies.txt before the next scheduled run." >&2
    return 1
  fi
  set -- --config "$COOKIE_FILE" --strict
  if [ "$SUMMARY_ONLY" = true ]; then set -- "$@" --summary-only; fi
  if weibo-checkin "$@"; then
    echo "$(date '+%F %T') | check-in succeeded"
  else
    echo "$(date '+%F %T') | check-in failed, check the configuration and account status" >&2
    return 1
  fi
}

echo "Daily check-in scheduled at $RUN_AT (${TZ:-container time})"
last_run_date=""
if [ "$RUN_ON_START" = true ]; then
  if [ "$(date '+%H:%M')" = "$RUN_AT" ]; then last_run_date="$(date '+%F')"; fi
  run_checkin || true
fi

while true; do
  now_time="$(date '+%H:%M')"
  today="$(date '+%F')"
  if [ "$now_time" = "$RUN_AT" ] && [ "$last_run_date" != "$today" ]; then
    last_run_date="$today"
    run_checkin || true
  fi
  sleep 20
done
