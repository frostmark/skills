#!/usr/bin/env bash
# bybit-sign.sh — Bash helper for Bybit V5 API with HMAC-SHA256 signing
# Source this file: source scripts/bybit-sign.sh
#
# Required env vars:
#   BYBIT_API_KEY      — API key
#   BYBIT_API_SECRET   — API secret
#   BYBIT_ENV          — "testnet" or "mainnet" (default: testnet)
#
# Functions:
#   bybit_public  endpoint params   — GET without auth (market data)
#   bybit_get     endpoint params   — GET with auth
#   bybit_post    endpoint body     — POST with auth
#
# Dependencies: curl, openssl

set -euo pipefail

_bybit_base_url() {
  if [[ "${BYBIT_ENV:-testnet}" == "mainnet" ]]; then
    echo "https://api.bybit.com"
  else
    echo "https://api-testnet.bybit.com"
  fi
}

_bybit_timestamp() {
  # Try python3 first (most accurate), fall back to perl, then date
  if command -v python3 &>/dev/null; then
    python3 -c 'import time; print(int(time.time() * 1000))'
  elif command -v perl &>/dev/null; then
    perl -MTime::HiRes -e 'printf "%d\n", Time::HiRes::time()*1000'
  elif [[ "$(uname)" == "Darwin" ]]; then
    # macOS date doesn't support %N, use seconds * 1000
    echo "$(( $(date +%s) * 1000 ))"
  else
    date +%s%3N
  fi
}

_bybit_sign() {
  local timestamp="$1"
  local api_key="$2"
  local recv_window="$3"
  local payload="$4"
  local secret="$5"

  local sign_str="${timestamp}${api_key}${recv_window}${payload}"
  echo -n "$sign_str" | openssl dgst -sha256 -hmac "$secret" | sed 's/.*= //'
}

# GET request — public endpoint (no auth)
# Usage: bybit_public "/v5/market/tickers" "category=linear&symbol=BTCUSDT"
bybit_public() {
  local endpoint="$1"
  local params="${2:-}"
  local base_url
  base_url=$(_bybit_base_url)

  local url="${base_url}${endpoint}"
  if [[ -n "$params" ]]; then
    url="${url}?${params}"
  fi

  curl -s --connect-timeout 10 --max-time 30 -X GET "$url" \
    -H "Content-Type: application/json"
}

# GET request — authenticated endpoint
# Usage: bybit_get "/v5/account/wallet-balance" "accountType=UNIFIED"
bybit_get() {
  local endpoint="$1"
  local params="${2:-}"
  local base_url
  base_url=$(_bybit_base_url)

  local timestamp
  timestamp=$(_bybit_timestamp)
  local recv_window="5000"
  local api_key="${BYBIT_API_KEY:?BYBIT_API_KEY not set}"
  local api_secret="${BYBIT_API_SECRET:?BYBIT_API_SECRET not set}"

  local signature
  signature=$(_bybit_sign "$timestamp" "$api_key" "$recv_window" "$params" "$api_secret")

  local url="${base_url}${endpoint}"
  if [[ -n "$params" ]]; then
    url="${url}?${params}"
  fi

  curl -s --connect-timeout 10 --max-time 30 -X GET "$url" \
    -H "Content-Type: application/json" \
    -H "X-BAPI-API-KEY: ${api_key}" \
    -H "X-BAPI-TIMESTAMP: ${timestamp}" \
    -H "X-BAPI-SIGN: ${signature}" \
    -H "X-BAPI-RECV-WINDOW: ${recv_window}"
}

# POST request — authenticated endpoint
# Usage: bybit_post "/v5/order/create" '{"category":"linear","symbol":"BTCUSDT",...}'
bybit_post() {
  local endpoint="$1"
  local body="${2:-{\}}"
  local base_url
  base_url=$(_bybit_base_url)

  local timestamp
  timestamp=$(_bybit_timestamp)
  local recv_window="5000"
  local api_key="${BYBIT_API_KEY:?BYBIT_API_KEY not set}"
  local api_secret="${BYBIT_API_SECRET:?BYBIT_API_SECRET not set}"

  local signature
  signature=$(_bybit_sign "$timestamp" "$api_key" "$recv_window" "$body" "$api_secret")

  local url="${base_url}${endpoint}"

  curl -s --connect-timeout 10 --max-time 30 -X POST "$url" \
    -H "Content-Type: application/json" \
    -H "X-BAPI-API-KEY: ${api_key}" \
    -H "X-BAPI-TIMESTAMP: ${timestamp}" \
    -H "X-BAPI-SIGN: ${signature}" \
    -H "X-BAPI-RECV-WINDOW: ${recv_window}" \
    -d "$body"
}
