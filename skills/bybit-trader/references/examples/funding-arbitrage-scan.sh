#!/usr/bin/env bash
# Scan all linear perpetuals for extreme funding rates
# Public endpoint — no auth required

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

# Get all linear tickers
response=$(bybit_public "/v5/market/tickers" "category=linear")

# Parse and display top funding rates using python3
echo "$response" | python3 -c "
import json, sys

data = json.load(sys.stdin)
tickers = data.get('result', {}).get('list', [])

# Filter for active symbols with funding data
funded = []
for t in tickers:
    rate = float(t.get('fundingRate', '0') or '0')
    volume = float(t.get('turnover24h', '0') or '0')
    if rate != 0 and volume > 1_000_000:  # min \$1M daily volume
        funded.append({
            'symbol': t['symbol'],
            'rate_8h': rate,
            'rate_annual': rate * 3 * 365,
            'price': t['lastPrice'],
            'volume_24h': volume,
            'oi': t.get('openInterestValue', '0')
        })

# Sort by absolute funding rate
funded.sort(key=lambda x: abs(x['rate_8h']), reverse=True)

print(f'{'Symbol':<16} {'8h Rate':>10} {'Annual':>10} {'Volume 24h':>14} {'OI Value':>14}')
print('-' * 70)
for f in funded[:20]:
    sign = '+' if f['rate_8h'] > 0 else ''
    print(f\"{f['symbol']:<16} {sign}{f['rate_8h']*100:>9.4f}% {sign}{f['rate_annual']*100:>8.2f}% \${f['volume_24h']:>12,.0f} \${float(f['oi']):>12,.0f}\")
"
