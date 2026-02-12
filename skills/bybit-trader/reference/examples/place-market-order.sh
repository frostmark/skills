#!/usr/bin/env bash
# Place a market buy order for 0.01 BTC
# Auth required — ALWAYS confirm with user before running

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_post "/v5/order/create" '{
  "category": "linear",
  "symbol": "BTCUSDT",
  "side": "Buy",
  "orderType": "Market",
  "qty": "0.01",
  "timeInForce": "IOC",
  "positionIdx": 0
}'

# Response result:
#   orderId, orderLinkId
#
# Market orders fill immediately — check execution:
# bybit_get "/v5/execution/list" "category=linear&symbol=BTCUSDT&limit=1"
