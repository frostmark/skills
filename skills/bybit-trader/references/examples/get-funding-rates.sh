#!/usr/bin/env bash
# Get historical funding rates for BTCUSDT (last 50)
# Public endpoint — no auth required

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_public "/v5/market/funding/history" "category=linear&symbol=BTCUSDT&limit=50"

# Response result.list[]:
#   symbol, fundingRate, fundingRateTimestamp
#
# Annualized = fundingRate * 3 * 365
