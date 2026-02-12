#!/usr/bin/env bash
# Cancel an active order by orderId
# Auth required — ALWAYS confirm with user before running

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

# First, list active orders to find the orderId:
# bybit_get "/v5/order/realtime" "category=linear&symbol=BTCUSDT"

# Then cancel (replace ORDER_ID with actual orderId):
bybit_post "/v5/order/cancel" '{
  "category": "linear",
  "symbol": "BTCUSDT",
  "orderId": "ORDER_ID"
}'

# Verify cancellation:
# bybit_get "/v5/order/realtime" "category=linear&symbol=BTCUSDT"
