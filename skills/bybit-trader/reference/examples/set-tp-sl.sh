#!/usr/bin/env bash
# Set take profit and stop loss on an existing BTCUSDT position
# Auth required — ALWAYS confirm with user before running

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_post "/v5/position/trading-stop" '{
  "category": "linear",
  "symbol": "BTCUSDT",
  "takeProfit": "105000",
  "stopLoss": "95000",
  "tpTriggerBy": "MarkPrice",
  "slTriggerBy": "MarkPrice",
  "positionIdx": 0
}'

# positionIdx: 0 = one-way mode, 1 = hedge-buy, 2 = hedge-sell
