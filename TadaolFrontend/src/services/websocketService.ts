// Enhanced WebSocket Service for Real-time Trading Updates
class WebSocketService {
  private socket: WebSocket | null = null;
  private reconnectAttempts = 0;
  private maxReconnectAttempts = 5;
  private reconnectDelay = 1000;
  private eventListeners: Map<string, Function[]> = new Map();

  connect(url: string): Promise<void> {
    return new Promise((resolve, reject) => {
      try {
        this.socket = new WebSocket(url);
        
        this.socket.onopen = () => {
          console.log('WebSocket connected');
          this.reconnectAttempts = 0;
          resolve();
        };

        this.socket.onmessage = (event) => {
          try {
            const data = JSON.parse(event.data);
            this.handleMessage(data);
          } catch (error) {
            console.error('Failed to parse WebSocket message:', error);
          }
        };

        this.socket.onclose = () => {
          console.log('WebSocket disconnected');
          this.attemptReconnect();
        };

        this.socket.onerror = (error) => {
          console.error('WebSocket error:', error);
          reject(error);
        };
      } catch (error) {
        reject(error);
      }
    });
  }

  private handleMessage(data: any) {
    const { type, payload } = data;
    
    // Trigger event listeners
    const listeners = this.eventListeners.get(type);
    if (listeners) {
      listeners.forEach(listener => listener(payload));
    }

    // Also dispatch custom events for React components
    const customEvent = new CustomEvent(`websocket:${type}`, {
      detail: payload
    });
    window.dispatchEvent(customEvent);

    console.log('WebSocket message received:', data);
  }

  // Event listener management
  addEventListener(type: string, callback: Function) {
    if (!this.eventListeners.has(type)) {
      this.eventListeners.set(type, []);
    }
    this.eventListeners.get(type)!.push(callback);
  }

  removeEventListener(type: string, callback: Function) {
    const listeners = this.eventListeners.get(type);
    if (listeners) {
      const index = listeners.indexOf(callback);
      if (index > -1) {
        listeners.splice(index, 1);
      }
    }
  }

  // WebSocket methods
  send(data: any) {
    if (this.socket && this.socket.readyState === WebSocket.OPEN) {
      this.socket.send(JSON.stringify(data));
    } else {
      console.warn('WebSocket is not connected');
    }
  }

  // Specific trading methods
  subscribeToSymbol(symbol: string) {
    this.send({
      type: 'subscribe',
      payload: { symbol, channel: 'symbol' }
    });
  }

  unsubscribeFromSymbol(symbol: string) {
    this.send({
      type: 'unsubscribe',
      payload: { symbol, channel: 'symbol' }
    });
  }

  subscribeToAccount(accountId: string) {
    this.send({
      type: 'subscribe',
      payload: { accountId, channel: 'account' }
    });
  }

  subscribeToOrders() {
    this.send({
      type: 'subscribe',
      payload: { channel: 'orders' }
    });
  }

  subscribeToPositions() {
    this.send({
      type: 'subscribe',
      payload: { channel: 'positions' }
    });
  }

  subscribeToSignals() {
    this.send({
      type: 'subscribe',
      payload: { channel: 'signals' }
    });
  }

  disconnect() {
    if (this.socket) {
      this.socket.close();
      this.socket = null;
    }
    this.eventListeners.clear();
  }

  private attemptReconnect() {
    if (this.reconnectAttempts < this.maxReconnectAttempts) {
      this.reconnectAttempts++;
      console.log(`Attempting to reconnect... (${this.reconnectAttempts}/${this.maxReconnectAttempts})`);
      
      setTimeout(() => {
        if (this.socket?.url) {
          this.connect(this.socket.url).catch(error => {
            console.error('Reconnection failed:', error);
          });
        }
      }, this.reconnectDelay * this.reconnectAttempts);
    }
  }

  // Utility methods
  isConnected(): boolean {
    return this.socket?.readyState === WebSocket.OPEN;
  }

  getReadyState(): number {
    return this.socket?.readyState ?? WebSocket.CLOSED;
  }
}

// Export singleton instance
export default new WebSocketService();

// Export types for TypeScript
export interface WebSocketMessage {
  type: string;
  payload: any;
}

// Backend Event Types (as specified in requirements)
export interface OrderPlacedEvent {
  type: 'OrderPlacedEvent';
  payload: {
    orderId: string;
    symbol: string;
    side: 'BUY' | 'SELL';
    quantity: number;
    price: number;
    orderType: string;
    status: string;
    userId: string;
    timestamp: string;
    createdAt: string;
  };
}

export interface AiSignalGeneratedEvent {
  type: 'AiSignalGeneratedEvent';
  payload: {
    signalId: string;
    symbol: string;
    signalType: 'BUY' | 'SELL' | 'HOLD';
    confidence: number;
    price: number;
    timeframe: string;
    indicators: any;
    explanation: string;
    userId: string;
    timestamp: string;
    generatedAt: string;
    expiresAt?: string;
  };
}

export interface OrderUpdateMessage {
  type: 'orderUpdate';
  payload: {
    id: string;
    symbol: string;
    side: string;
    quantity: number;
    price: number;
    status: string;
    timestamp: string;
  };
}

export interface PositionUpdateMessage {
  type: 'positionUpdate';
  payload: {
    id: string;
    symbol: string;
    side: string;
    quantity: number;
    entryPrice: number;
    currentPrice: number;
    pnl: number;
    status: string;
  };
}

export interface SignalMessage {
  type: 'newSignal';
  payload: {
    id: string;
    symbol: string;
    signalType: string;
    confidence: number;
    timestamp: string;
    explanation?: string;
  };
}

export interface TradeUpdateMessage {
  type: 'tradeUpdate';
  payload: {
    id: string;
    orderId: string;
    symbol: string;
    side: string;
    quantity: number;
    price: number;
    commission: number;
    timestamp: string;
  };
}

export interface PortfolioUpdateMessage {
  type: 'portfolioUpdate';
  payload: {
    totalValue: number;
    availableBalance: number;
    totalPnL: number;
    positions: any[];
  };
}

export interface AiActionMessage {
  type: 'newAiAction';
  payload: {
    id: string;
    symbol: string;
    action: string;
    confidence: number;
    createdAt: string;
    requiresApproval: boolean;
  };
}

export interface RiskAlertMessage {
  type: 'riskAlert';
  payload: {
    id: string;
    alertType: string;
    message: string;
    symbol?: string;
    timestamp: string;
    severity: string;
  };
}
