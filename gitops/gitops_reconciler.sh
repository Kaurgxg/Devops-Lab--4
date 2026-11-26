#!/usr/bin/env bash
# Reconcile live state with the desired state declared in Git.
set -e
cd "$(dirname "$0")"
DESIRED=$(jq -r '.replicas' git-state/manifest.json)
LIVE=$(jq -r '.replicas' live-state/status.json)
echo "[GIT SYNC] desired replicas=$DESIRED, live replicas=$LIVE"
if [ "$DESIRED" != "$LIVE" ]; then
  echo "[DRIFT DETECTED] Live state had replicas=$LIVE; mutating live state to match Git..."
  jq --argjson r "$DESIRED" '.replicas=$r' live-state/status.json > /tmp/s.json \
    && mv /tmp/s.json live-state/status.json
fi
echo "[RECONCILED] Live state converged to desired Git state (replicas=$(jq -r '.replicas' live-state/status.json), drift=0)"
