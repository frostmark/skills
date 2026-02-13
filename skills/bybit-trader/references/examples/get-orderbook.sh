#!/usr/bin/env bash
# Get orderbook depth for BTCUSDT (top 25 levels)
# Public endpoint — no auth required

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_public "/v5/market/orderbook" "category=linear&symbol=BTCUSDT&limit=25"

# Response:
#   b[][] — bids: [[price, size], ...]
#   a[][] — asks: [[price, size], ...]
