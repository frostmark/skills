#!/usr/bin/env bash
# Get all open positions (linear USDT perpetuals)
# Auth required

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_get "/v5/position/list" "category=linear&settleCoin=USDT"

# Response result.list[]:
#   symbol, side, size, avgPrice, markPrice, positionValue,
#   leverage, unrealisedPnl, cumRealisedPnl,
#   takeProfit, stopLoss, liqPrice
