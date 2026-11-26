#!/usr/bin/env bash
# Progressive canary rollout with an error-rate rollback guard.
# Error rates are simulated; set CANARY_ERR_AT_50=3.1 to demonstrate a rollback.
STEPS=(10 50 100)
MAX_ERR_PCT=2.0
get_error_rate() {   # replace with a real metrics query (Prometheus, logs, ...)
  case "$1" in
    10) echo "${CANARY_ERR_AT_10:-0.1}" ;;
    50) echo "${CANARY_ERR_AT_50:-0.2}" ;;
    *)  echo "${CANARY_ERR_AT_100:-0.2}" ;;
  esac
}
for pct in "${STEPS[@]}"; do
  echo "Shifting ${pct}% traffic to canary..."
  err=$(get_error_rate "$pct")
  if awk "BEGIN{exit !($err > $MAX_ERR_PCT)}"; then
    echo "[ROLLBACK] Error rate ${err}% > ${MAX_ERR_PCT}% at ${pct}% - reverting to stable version"
    exit 1
  fi
  echo "  Error: ${err}% (OK)"
done
echo "[PROMOTED] Canary promoted to 100% traffic"
