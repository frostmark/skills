#!/usr/bin/env bash
# Get wallet balance for Unified Trading Account
# Auth required

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

bybit_get "/v5/account/wallet-balance" "accountType=UNIFIED"

# Response result.list[0]:
#   totalEquity, totalWalletBalance, totalAvailableBalance,
#   totalPerpUPL, totalInitialMargin, totalMaintenanceMargin,
#   coin[]: {coin, equity, walletBalance, availableToWithdraw, unrealisedPnl}
