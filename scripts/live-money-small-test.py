#!/usr/bin/env python3
"""
TADAOL Live Money Small Test Script
This script performs a safe first live trade with small amount (10-20 USD)
Author: TADAOL v5.0 Trading Team
Version: 1.0
"""

import requests
import json
import time
import sys
import os
from datetime import datetime
from typing import Dict, Optional, Tuple

# Configuration
API_BASE = os.getenv('TADAOL_API_BASE', 'https://api.tadaol.com')
ADMIN_EMAIL = os.getenv('TADAOL_ADMIN_EMAIL', 'admin@tadaol.com')
ADMIN_PASSWORD = os.getenv('TADAOL_ADMIN_PASSWORD', 'Admin123!')
SMALL_AMOUNT = float(os.getenv('SMALL_AMOUNT', '15.0'))  # USD
SYMBOL = os.getenv('TRADING_SYMBOL', 'BTCUSDT')
STOP_LOSS_PERCENT = float(os.getenv('STOP_LOSS_PERCENT', '5.0'))  # 5%
TAKE_PROFIT_PERCENT = float(os.getenv('TAKE_PROFIT_PERCENT', '6.0'))  # 6%
TELEGRAM_BOT_TOKEN = os.getenv('TELEGRAM_BOT_TOKEN')
TELEGRAM_CHAT_ID = os.getenv('TELEGRAM_CHAT_ID', '@tadaol_alerts')

# Colors for output
RED = '\033[0;31m'
GREEN = '\033[0;32m'
YELLOW = '\033[1;33m'
BLUE = '\033[0;34m'
NC = '\033[0m'  # No Color

class LiveMoneyTester:
    def __init__(self):
        self.api_base = API_BASE
        self.session = requests.Session()
        self.jwt_token = None
        self.refresh_token = None
        self.account_id = None
        
    def log(self, message: str, color: str = None):
        """Log message with color"""
        timestamp = datetime.now().strftime("%H:%M:%S")
        prefix = f"[{timestamp}] "
        if color:
            print(f"{color}{prefix}{message}{NC}")
        else:
            print(f"{prefix}{message}")
    
    def send_telegram_alert(self, message: str):
        """Send alert to Telegram"""
        if not TELEGRAM_BOT_TOKEN:
            return
            
        try:
            url = f"https://api.telegram.org/bot{TELEGRAM_BOT_TOKEN}/sendMessage"
            data = {
                'chat_id': TELEGRAM_CHAT_ID,
                'text': f"🔔 TADAOL Live Money Test: {message}"
            }
            response = requests.post(url, data=data, timeout=10)
            if response.status_code != 200:
                self.log(f"Failed to send Telegram alert: {response.text}", RED)
        except Exception as e:
            self.log(f"Telegram alert error: {str(e)}", RED)
    
    def login(self) -> bool:
        """Login to get JWT token"""
        try:
            self.log("🔐 Logging in to TADAOL system...")
            
            response = self.session.post(
                f"{self.api_base}/api/auth/login",
                json={
                    "email": ADMIN_EMAIL,
                    "password": ADMIN_PASSWORD
                },
                timeout=30
            )
            
            if response.status_code == 200:
                data = response.json()
                self.jwt_token = data['token']
                self.refresh_token = data['refreshToken']
                self.session.headers.update({
                    'Authorization': f'Bearer {self.jwt_token}',
                    'Content-Type': 'application/json'
                })
                self.log("✅ Login successful", GREEN)
                return True
            else:
                self.log(f"❌ Login failed: {response.status_code} - {response.text}", RED)
                return False
                
        except Exception as e:
            self.log(f"❌ Login error: {str(e)}", RED)
            return False
    
    def get_live_account(self) -> Optional[str]:
        """Get live trading account ID"""
        try:
            self.log("📋 Getting live trading account...")
            
            response = self.session.get(
                f"{self.api_base}/api/accounts",
                timeout=30
            )
            
            if response.status_code == 200:
                accounts = response.json()
                for account in accounts:
                    if account.get('tradingMode') == 'Live':
                        self.account_id = str(account['id'])
                        self.log(f"✅ Found live account: {account['name']} (ID: {self.account_id})", GREEN)
                        return self.account_id
                
                self.log("❌ No live trading account found", RED)
                return None
            else:
                self.log(f"❌ Failed to get accounts: {response.status_code}", RED)
                return None
                
        except Exception as e:
            self.log(f"❌ Error getting accounts: {str(e)}", RED)
            return None
    
    def check_account_balance(self) -> Optional[float]:
        """Check account balance"""
        try:
            self.log("💰 Checking account balance...")
            
            response = self.session.get(
                f"{self.api_base}/api/accounts/{self.account_id}",
                timeout=30
            )
            
            if response.status_code == 200:
                account = response.json()
                balance = account.get('balance', 0)
                self.log(f"💵 Account balance: ${balance:.2f}", GREEN)
                return balance
            else:
                self.log(f"❌ Failed to get balance: {response.status_code}", RED)
                return None
                
        except Exception as e:
            self.log(f"❌ Error checking balance: {str(e)}", RED)
            return None
    
    def get_symbol_price(self) -> Optional[float]:
        """Get current symbol price"""
        try:
            self.log(f"📈 Getting current {SYMBOL} price...")
            
            response = self.session.get(
                f"{self.api_base}/api/symbols/{SYMBOL}",
                timeout=30
            )
            
            if response.status_code == 200:
                symbol_data = response.json()
                price = symbol_data.get('price', 0)
                self.log(f"💹 Current {SYMBOL} price: ${price:.2f}", GREEN)
                return price
            else:
                self.log(f"❌ Failed to get symbol price: {response.status_code}", RED)
                return None
                
        except Exception as e:
            self.log(f"❌ Error getting price: {str(e)}", RED)
            return None
    
    def calculate_order_params(self, current_price: float) -> Dict:
        """Calculate order parameters"""
        # Calculate quantity for the small amount
        quantity = round(SMALL_AMOUNT / current_price, 6)
        
        # Calculate stop loss and take profit prices
        stop_loss_price = round(current_price * (1 - STOP_LOSS_PERCENT / 100), 2)
        take_profit_price = round(current_price * (1 + TAKE_PROFIT_PERCENT / 100), 2)
        
        self.log(f"📊 Order parameters:")
        self.log(f"   Amount: ${SMALL_AMOUNT:.2f}")
        self.log(f"   Quantity: {quantity} {SYMBOL.replace('USDT', '')}")
        self.log(f"   Stop Loss: ${stop_loss_price:.2f} (-{STOP_LOSS_PERCENT}%)")
        self.log(f"   Take Profit: ${take_profit_price:.2f} (+{TAKE_PROFIT_PERCENT}%)")
        
        return {
            'quantity': quantity,
            'stop_loss_price': stop_loss_price,
            'take_profit_price': take_profit_price
        }
    
    def place_market_order(self, quantity: float) -> Optional[str]:
        """Place market buy order"""
        try:
            self.log("🛒 Placing market buy order...")
            
            response = self.session.post(
                f"{self.api_base}/api/orders",
                json={
                    "accountId": self.account_id,
                    "symbol": SYMBOL,
                    "side": "BUY",
                    "type": "MARKET",
                    "quantity": quantity,
                    "timeInForce": "GTC"
                },
                timeout=30
            )
            
            if response.status_code == 201:
                order = response.json()
                self.log(f"✅ Market order placed: {order['id']}", GREEN)
                self.send_telegram_alert(f"Market BUY order placed for {quantity} {SYMBOL} at ~${SMALL_AMOUNT:.2f}")
                return order['id']
            else:
                self.log(f"❌ Failed to place order: {response.status_code} - {response.text}", RED)
                return None
                
        except Exception as e:
            self.log(f"❌ Error placing order: {str(e)}", RED)
            return None
    
    def set_stop_loss(self, position_id: str, stop_loss_price: float) -> bool:
        """Set stop loss for position"""
        try:
            self.log(f"🛡️ Setting stop loss at ${stop_loss_price:.2f}...")
            
            response = self.session.post(
                f"{self.api_base}/api/positions/{position_id}/set-sl",
                json={"stopPrice": stop_loss_price},
                timeout=30
            )
            
            if response.status_code == 200:
                self.log("✅ Stop loss set successfully", GREEN)
                return True
            else:
                self.log(f"❌ Failed to set stop loss: {response.status_code}", RED)
                return False
                
        except Exception as e:
            self.log(f"❌ Error setting stop loss: {str(e)}", RED)
            return False
    
    def set_take_profit(self, position_id: str, take_profit_price: float) -> bool:
        """Set take profit for position"""
        try:
            self.log(f"🎯 Setting take profit at ${take_profit_price:.2f}...")
            
            response = self.session.post(
                f"{self.api_base}/api/positions/{position_id}/set-tp",
                json={"takeProfitPrice": take_profit_price},
                timeout=30
            )
            
            if response.status_code == 200:
                self.log("✅ Take profit set successfully", GREEN)
                return True
            else:
                self.log(f"❌ Failed to set take profit: {response.status_code}", RED)
                return False
                
        except Exception as e:
            self.log(f"❌ Error setting take profit: {str(e)}", RED)
            return False
    
    def monitor_position(self, order_id: str, timeout_seconds: int = 300) -> Optional[str]:
        """Monitor position until it's filled or timeout"""
        self.log(f"👁️ Monitoring position (timeout: {timeout_seconds}s)...")
        start_time = time.time()
        
        while time.time() - start_time < timeout_seconds:
            try:
                # Check orders
                response = self.session.get(
                    f"{self.api_base}/api/orders?accountId={self.account_id}",
                    timeout=10
                )
                
                if response.status_code == 200:
                    orders = response.json().get('data', [])
                    order_found = False
                    
                    for order in orders:
                        if order['id'] == order_id:
                            order_found = True
                            if order['status'] == 'FILLED':
                                self.log("✅ Order filled successfully", GREEN)
                                return self.get_position_from_order(order_id)
                            elif order['status'] in ['CANCELLED', 'REJECTED']:
                                self.log(f"❌ Order {order['status']}: {order.get('rejectReason', 'Unknown reason')}", RED)
                                return None
                    
                    if not order_found:
                        # Order not found, check if we have a position
                        return self.get_latest_position()
                
                time.sleep(5)  # Check every 5 seconds
                
            except Exception as e:
                self.log(f"⚠️ Error monitoring position: {str(e)}", YELLOW)
                time.sleep(5)
        
        self.log("⏰ Position monitoring timeout", YELLOW)
        return None
    
    def get_position_from_order(self, order_id: str) -> Optional[str]:
        """Get position ID from order"""
        try:
            response = self.session.get(
                f"{self.api_base}/api/positions?accountId={self.account_id}",
                timeout=30
            )
            
            if response.status_code == 200:
                positions = response.json()
                for position in positions:
                    if position.get('orderId') == order_id:
                        position_id = str(position['id'])
                        self.log(f"📊 Found position: {position_id}", GREEN)
                        return position_id
            return None
        except Exception as e:
            self.log(f"❌ Error getting position: {str(e)}", RED)
            return None
    
    def get_latest_position(self) -> Optional[str]:
        """Get latest position for the account"""
        try:
            response = self.session.get(
                f"{self.api_base}/api/positions?accountId={self.account_id}",
                timeout=30
            )
            
            if response.status_code == 200:
                positions = response.json()
                if positions:
                    latest_position = positions[0]  # Get most recent
                    position_id = str(latest_position['id'])
                    self.log(f"📊 Latest position: {position_id}", GREEN)
                    return position_id
            return None
        except Exception as e:
            self.log(f"❌ Error getting latest position: {str(e)}", RED)
            return None
    
    def partial_close_position(self, position_id: str, percentage: float = 50.0) -> bool:
        """Partially close position"""
        try:
            self.log(f"📤 Partially closing {percentage}% of position...")
            
            response = self.session.post(
                f"{self.api_base}/api/positions/{position_id}/partial-close",
                json={"percentage": percentage},
                timeout=30
            )
            
            if response.status_code == 200:
                self.log(f"✅ {percentage}% position closed successfully", GREEN)
                self.send_telegram_alert(f"Partial close executed: {percentage}% of position closed")
                return True
            else:
                self.log(f"❌ Failed to partial close: {response.status_code}", RED)
                return False
                
        except Exception as e:
            self.log(f"❌ Error partial closing: {str(e)}", RED)
            return False
    
    def close_position(self, position_id: str) -> bool:
        """Close entire position"""
        try:
            self.log("🔒 Closing position...")
            
            response = self.session.post(
                f"{self.api_base}/api/positions/{position_id}/close",
                timeout=30
            )
            
            if response.status_code == 200:
                self.log("✅ Position closed successfully", GREEN)
                self.send_telegram_alert("Position closed successfully")
                return True
            else:
                self.log(f"❌ Failed to close position: {response.status_code}", RED)
                return False
                
        except Exception as e:
            self.log(f"❌ Error closing position: {str(e)}", RED)
            return False
    
    def emergency_stop(self) -> bool:
        """Emergency stop - close all positions"""
        try:
            self.log("🚨 EMERGENCY STOP - Closing all positions...")
            
            response = self.session.post(
                f"{self.api_base}/api/admin/emergency-stop",
                timeout=30
            )
            
            if response.status_code == 200:
                self.log("✅ Emergency stop executed", GREEN)
                self.send_telegram_alert("EMERGENCY STOP EXECUTED - All positions closed")
                return True
            else:
                self.log(f"❌ Failed emergency stop: {response.status_code}", RED)
                return False
                
        except Exception as e:
            self.log(f"❌ Emergency stop error: {str(e)}", RED)
            return False
    
    def run_test(self) -> bool:
        """Run the complete live money test"""
        self.log("🚀 Starting TADAOL Live Money Small Test", BLUE)
        self.log(f"⚠️ WARNING: Using real money - ${SMALL_AMOUNT:.2f}", YELLOW)
        self.log("=" * 50)
        
        try:
            # Step 1: Login
            if not self.login():
                return False
            
            # Step 2: Get live account
            if not self.get_live_account():
                return False
            
            # Step 3: Check balance
            balance = self.check_account_balance()
            if balance is None or balance < SMALL_AMOUNT:
                self.log(f"❌ Insufficient balance. Need: ${SMALL_AMOUNT:.2f}, Have: ${balance:.2f}", RED)
                return False
            
            # Step 4: Get current price
            current_price = self.get_symbol_price()
            if current_price is None:
                return False
            
            # Step 5: Calculate order parameters
            order_params = self.calculate_order_params(current_price)
            
            # Step 6: Place market order
            order_id = self.place_market_order(order_params['quantity'])
            if not order_id:
                return False
            
            # Step 7: Monitor position
            position_id = self.monitor_position(order_id)
            if not position_id:
                self.log("❌ Failed to get position", RED)
                return False
            
            # Step 8: Set stop loss and take profit
            if not self.set_stop_loss(position_id, order_params['stop_loss_price']):
                return False
            
            if not self.set_take_profit(position_id, order_params['take_profit_price']):
                return False
            
            self.log("=" * 50)
            self.log("🎊 Live trade setup complete!", GREEN)
            self.log("📊 Position is protected with:")
            self.log(f"   🛡️ Stop Loss: ${order_params['stop_loss_price']:.2f}")
            self.log(f"   🎯 Take Profit: ${order_params['take_profit_price']:.2f}")
            self.log("📱 Monitoring via Telegram notifications")
            self.log("=" * 50)
            
            # Step 9: Wait a bit then partial close
            self.log("⏳ Waiting 30 seconds before partial close...")
            time.sleep(30)
            
            if not self.partial_close_position(position_id, 50.0):
                return False
            
            # Step 10: Wait a bit more then close completely
            self.log("⏳ Waiting 30 seconds before final close...")
            time.sleep(30)
            
            if not self.close_position(position_id):
                return False
            
            self.log("=" * 50)
            self.log("🎉 Live Money Small Test COMPLETED!", GREEN)
            self.log("✅ All steps executed successfully")
            self.log("📊 Trade was executed and closed safely")
            self.log("📱 Telegram alerts were sent")
            self.log("=" * 50)
            
            self.send_telegram_alert(f"Live Money Small Test COMPLETED successfully! Amount: ${SMALL_AMOUNT:.2f}")
            return True
            
        except KeyboardInterrupt:
            self.log("\n⚠️ Test interrupted by user", YELLOW)
            self.emergency_stop()
            return False
        except Exception as e:
            self.log(f"❌ Test failed: {str(e)}", RED)
            self.emergency_stop()
            return False

def main():
    """Main function"""
    print(f"{BLUE}{'='*60}{NC}")
    print(f"{BLUE}  TADAOL Live Money Small Test{NC}")
    print(f"{BLUE}  Safe First Live Trade Script{NC}")
    print(f"{BLUE}{'='*60}{NC}")
    print("")
    
    # Safety check
    if SMALL_AMOUNT > 50:
        print(f"{RED}❌ ERROR: Amount too high! Max allowed: $50.00{NC}")
        print(f"{RED}   Requested: ${SMALL_AMOUNT:.2f}{NC}")
        sys.exit(1)
    
    if SMALL_AMOUNT < 5:
        print(f"{RED}❌ ERROR: Amount too low! Min required: $5.00{NC}")
        print(f"{RED}   Requested: ${SMALL_AMOUNT:.2f}{NC}")
        sys.exit(1)
    
    print(f"{YELLOW}⚠️  SAFETY WARNING:{NC}")
    print(f"{YELLOW}   This script will trade REAL money!{NC}")
    print(f"{YELLOW}   Amount: ${SMALL_AMOUNT:.2f}{NC}")
    print(f"{YELLOW}   Symbol: {SYMBOL}{NC}")
    print(f"{YELLOW}   Stop Loss: -{STOP_LOSS_PERCENT}%{NC}")
    print(f"{YELLOW}   Take Profit: +{TAKE_PROFIT_PERCENT}%{NC}")
    print("")
    
    # Confirmation
    try:
        confirm = input(f"{YELLOW}Are you sure you want to continue? (type 'YES' to confirm): {NC}")
        if confirm != 'YES':
            print(f"{BLUE}❌ Test cancelled by user{NC}")
            sys.exit(0)
    except KeyboardInterrupt:
        print(f"\n{BLUE}❌ Test cancelled by user{NC}")
        sys.exit(0)
    
    # Run test
    tester = LiveMoneyTester()
    success = tester.run_test()
    
    if success:
        print(f"{GREEN}✅ Test completed successfully!{NC}")
        sys.exit(0)
    else:
        print(f"{RED}❌ Test failed!{NC}")
        sys.exit(1)

if __name__ == "__main__":
    main()
