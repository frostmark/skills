#!/usr/bin/env bash
# Full portfolio summary: balance + positions + active orders + recent PnL
# Auth required

source "$(dirname "$0")/../../scripts/bybit-sign.sh"

echo "=== WALLET BALANCE ==="
bybit_get "/v5/account/wallet-balance" "accountType=UNIFIED" | python3 -c "
import json, sys
data = json.load(sys.stdin)
acct = data.get('result', {}).get('list', [{}])[0]
print(f\"  Total Equity:     \${float(acct.get('totalEquity', 0)):>12,.2f}\")
print(f\"  Wallet Balance:   \${float(acct.get('totalWalletBalance', 0)):>12,.2f}\")
print(f\"  Available:        \${float(acct.get('totalAvailableBalance', 0)):>12,.2f}\")
print(f\"  Unrealised PnL:   \${float(acct.get('totalPerpUPL', 0)):>12,.2f}\")
print(f\"  Initial Margin:   \${float(acct.get('totalInitialMargin', 0)):>12,.2f}\")
print(f\"  Maint. Margin:    \${float(acct.get('totalMaintenanceMargin', 0)):>12,.2f}\")
"

echo ""
echo "=== OPEN POSITIONS ==="
bybit_get "/v5/position/list" "category=linear&settleCoin=USDT" | python3 -c "
import json, sys
data = json.load(sys.stdin)
positions = [p for p in data.get('result', {}).get('list', []) if float(p.get('size', 0)) > 0]
if not positions:
    print('  No open positions')
else:
    for p in positions:
        pnl = float(p.get('unrealisedPnl', 0))
        sign = '+' if pnl >= 0 else ''
        print(f\"  {p['symbol']:<12} {p['side']:<5} size={p['size']} entry={p['avgPrice']} mark={p['markPrice']} PnL={sign}\${pnl:,.2f} lev={p['leverage']}x\")
        if p.get('takeProfit'): print(f\"    TP={p['takeProfit']}\", end=' ')
        if p.get('stopLoss'): print(f\"SL={p['stopLoss']}\", end=' ')
        if p.get('liqPrice') and p['liqPrice'] != '0': print(f\"Liq={p['liqPrice']}\", end='')
        print()
"

echo ""
echo "=== ACTIVE ORDERS ==="
bybit_get "/v5/order/realtime" "category=linear&settleCoin=USDT" | python3 -c "
import json, sys
data = json.load(sys.stdin)
orders = data.get('result', {}).get('list', [])
if not orders:
    print('  No active orders')
else:
    for o in orders:
        print(f\"  {o['symbol']:<12} {o['side']:<5} {o['orderType']:<7} qty={o['qty']} price={o.get('price', 'market')} status={o['orderStatus']}\")
"

echo ""
echo "=== RECENT CLOSED PnL ==="
bybit_get "/v5/position/closed-pnl" "category=linear&limit=5" | python3 -c "
import json, sys
data = json.load(sys.stdin)
trades = data.get('result', {}).get('list', [])
if not trades:
    print('  No recent closed trades')
else:
    total = 0
    for t in trades:
        pnl = float(t.get('closedPnl', 0))
        total += pnl
        sign = '+' if pnl >= 0 else ''
        print(f\"  {t['symbol']:<12} {t['side']:<5} qty={t['qty']} entry={t['avgEntryPrice']} exit={t['avgExitPrice']} PnL={sign}\${pnl:,.2f}\")
    sign = '+' if total >= 0 else ''
    print(f\"  --- Total: {sign}\${total:,.2f}\")
"
