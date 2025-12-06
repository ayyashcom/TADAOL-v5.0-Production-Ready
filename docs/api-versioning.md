# TADAOL API Versioning Documentation

## Overview

TADAOL API now supports versioning to ensure backward compatibility and smooth evolution of the API. This document outlines the versioning strategy and implementation details.

## Versioning Strategy

### Current Version
- **Version**: 1.0
- **Status**: Active
- **Default**: Yes (when no version is specified)

### Versioning Approach
We use **URL Path Versioning** with fallback support:
- Primary: `/api/v1/endpoint`
- Fallback: Query parameter `?api-version=1.0`
- Fallback: Header `api-version: 1.0`

## API Endpoints

### Trading API v1.0

#### Create Order
```http
POST /api/v1/trading/orders
Authorization: Bearer <token>
Content-Type: application/json

{
  "symbol": "BTCUSDT",
  "side": "Buy",
  "type": "Market",
  "quantity": 0.001
}
```

#### Get Orders
```http
GET /api/v1/trading/orders/{accountId}
Authorization: Bearer <token>
```

#### Get Account Balance
```http
GET /api/v1/trading/accounts/{accountId}/balance
Authorization: Bearer <token>
```

#### Cancel Order
```http
POST /api/v1/trading/orders/{orderId}/cancel
Authorization: Bearer <token>
```

### AI API v1.0

#### Generate Signal
```http
GET /api/v1/ai/signal/{symbol}
Authorization: Bearer <token>
```

#### Get Market Analysis
```http
GET /api/v1/ai/analysis/{symbol}
Authorization: Bearer <token>
```

#### Get AI Status
```http
GET /api/v1/ai/status
Authorization: Bearer <token>
```

### Risk Management API v1.0

#### Get Risk Metrics
```http
GET /api/v1/risk/metrics/{accountId}
Authorization: Bearer <token>
```

#### Set Risk Limits
```http
POST /api/v1/risk/limits/{accountId}
Authorization: Bearer <token>
Content-Type: application/json

{
  "maxDailyLoss": 1000,
  "maxPositionSize": 10000,
  "maxLeverage": 10
}
```

#### Get Risk Alerts
```http
GET /api/v1/risk/alerts/{accountId}
Authorization: Bearer <token>
```

## Version Response Headers

All API responses include version information:

```http
API-Version: 1.0
API-Supported-Versions: 1.0
API-Deprecated-Versions: 
```

## Error Handling

### Version Not Found
```json
{
  "error": "Unsupported API Version",
  "message": "API version '2.0' is not supported",
  "supportedVersions": ["1.0"],
  "timestamp": "2025-11-10T20:25:00Z"
}
```

### Default Version Used
When no version is specified, the system uses v1.0 and includes:

```http
API-Version-Default: 1.0
API-Version-Warning: No version specified, using default version 1.0
```

## Migration Guide

### For v1.0 Users
- No changes required - all existing endpoints work
- Optional: Add version to URLs for future compatibility

### Best Practices
1. **Always specify version** in API calls
2. **Handle version headers** in your client
3. **Plan for deprecation** when new versions are released
4. **Test against multiple versions** during migration

## Version Deprecation Policy

- **Notice Period**: 6 months before deprecation
- **Sunset Period**: 3 months after deprecation
- **Communication**: Email, API headers, and dashboard notifications

## Future Versions

### Planned v1.1 Features
- Enhanced AI prediction models
- Additional order types
- Advanced risk metrics
- Real-time WebSocket improvements

### Planned v2.0 Features
- Breaking changes to response formats
- New authentication mechanism
- Enhanced rate limiting
- GraphQL support

## SDK Support

### .NET SDK
```csharp
var client = new TadaolClient("api-key", "v1.0");
var orders = await client.Trading.GetOrdersAsync(accountId);
```

### JavaScript SDK
```javascript
const client = new TadaolClient('api-key', 'v1.0');
const orders = await client.trading.getOrders(accountId);
```

## Rate Limiting by Version

Rate limits are enforced per API version:
- **v1.0**: 1000 requests/minute per user
- **v1.1**: 1200 requests/minute per user (planned)
- **v2.0**: 1500 requests/minute per user (planned)

## Testing

### Version-Specific Tests
```bash
# Test v1.0 endpoints
curl -H "api-version: 1.0" https://api.tadaol.com/api/trading/orders

# Test with URL version
curl https://api.tadaol.com/api/v1/trading/orders
```

## Monitoring and Analytics

API version usage is tracked:
- Request volume by version
- Error rates by version  
- Performance metrics by version
- Client adoption rates

## Support

For versioning-related questions:
- Documentation: https://docs.tadaol.com/api-versioning
- Support: api-support@tadaol.com
- Status Page: https://status.tadaol.com

---

*Last Updated: November 10, 2025*
*API Version: 1.0*
