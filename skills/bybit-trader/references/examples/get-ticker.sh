#!/usr/bin/env bash
# Get current ticker for BTCUSDT linear perpetual
# Public endpoint — no auth required

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_public "/v5/market/tickers" "category=linear&symbol=BTCUSDT"

# Response includes:
#   lastPrice, highPrice24h, lowPrice24h, volume24h, turnover24h,
#   price24hPcnt, fundingRate, nextFundingTime,
#   bid1Price, ask1Price, markPrice, indexPrice,
#   openInterest, openInterestValue
