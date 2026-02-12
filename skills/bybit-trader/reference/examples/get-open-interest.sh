#!/usr/bin/env bash
# Get open interest history for BTCUSDT (hourly, last 24h)
# Public endpoint — no auth required

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_public "/v5/market/open-interest" "category=linear&symbol=BTCUSDT&intervalTime=1h&limit=24"

# Response result.list[]:
#   openInterest, timestamp
