#!/usr/bin/env bash
# Place a limit buy order for 0.01 BTC at $90,000
# Auth required — ALWAYS confirm with user before running

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_post "/v5/order/create" '{
  "category": "linear",
  "symbol": "BTCUSDT",
  "side": "Buy",
  "orderType": "Limit",
  "qty": "0.01",
  "price": "90000",
  "timeInForce": "GTC",
  "positionIdx": 0
}'

# Response result:
#   orderId, orderLinkId
#
# After placing, verify:
# bybit_get "/v5/order/realtime" "category=linear&symbol=BTCUSDT"
