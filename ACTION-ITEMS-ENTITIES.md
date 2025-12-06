# 🚀 ACTION ITEMS - تحسينات الـ Entities

**التاريخ**: 4 ديسمبر 2025  
**الحالة**: تحضير للتطبيق  
**الأولوية**: حسب الترتيب

---

## 🔴 CRITICAL - يجب التطبيق فوراً

### [CRITICAL-001] AiAction - توحيد الخصائص المزدوجة

**الملف**: `src/Tadaol.Domain/Entities/AiAction.cs`

**المشكلة**:
- خصائص مزدوجة متعارضة (Symbol vs SymbolId)
- Confidence بنوع مختلف (decimal vs double)
- Type enum و SignalType نصي متطابق

**الحل المقترح**:
```csharp
// ✅ الإصدار الجديد
public class AiAction
{
    public Guid Id { get; private set; } = Guid.NewGuid();
    public Guid AccountId { get; private set; }
    public string Symbol { get; private set; } = string.Empty;  // استخدم String فقط
    public string SignalType { get; private set; } = string.Empty;  // Buy/Sell
    public decimal Confidence { get; private set; }  // 0-1 فقط
    public decimal SuggestedPrice { get; private set; }
    public decimal SuggestedQuantity { get; private set; }
    public string Status { get; private set; } = "Created";
    public bool RequireHumanApproval { get; private set; }
    public DateTime CreatedAt { get; private set; } = DateTime.UtcNow;
    public DateTime? ApprovedAt { get; private set; }
    public string? ApprovedBy { get; private set; }
    public string Notes { get; private set; } = string.Empty;
    
    // ❌ احذف هذه:
    // public Guid SymbolId { get; private set; }  // ❌ DELETE
    // public double ConfidenceScore { get; private set; }  // ❌ DELETE
    // public AiActionType Type { get; private set; }  // ❌ DELETE (استخدم SignalType string)
    
    // ✅ أضف التحقق:
    public AiAction(Guid accountId, string symbol, string signalType, decimal confidence, decimal suggestedPrice, decimal suggestedQuantity)
    {
        if (accountId == Guid.Empty)
            throw new ArgumentException("Account ID is required");
        if (string.IsNullOrWhiteSpace(symbol))
            throw new ArgumentException("Symbol is required");
        if (confidence < 0 || confidence > 1)
            throw new ArgumentException("Confidence must be between 0 and 1");
        if (suggestedPrice <= 0)
            throw new ArgumentException("Suggested price must be positive");
        if (suggestedQuantity <= 0)
            throw new ArgumentException("Suggested quantity must be positive");
        
        AccountId = accountId;
        Symbol = symbol.ToUpperInvariant();
        SignalType = signalType;
        Confidence = confidence;
        SuggestedPrice = suggestedPrice;
        SuggestedQuantity = suggestedQuantity;
    }
    
    // ✅ أضف طرق الحالة:
    public void Approve(string approvedBy)
    {
        if (string.IsNullOrWhiteSpace(approvedBy))
            throw new ArgumentException("ApprovedBy is required");
        
        Status = "Approved";
        ApprovedAt = DateTime.UtcNow;
        ApprovedBy = approvedBy;
    }
    
    public void Reject(string reason)
    {
        Status = "Rejected";
        Notes = reason;
    }
    
    public void Execute()
    {
        if (Status != "Approved" && RequireHumanApproval)
            throw new InvalidOperationException("Cannot execute without approval");
        
        Status = "Executed";
    }
}
```

**الملفات المتأثرة**:
- `Tadaol.Infrastructure/Persistence/TadaolDbContext.cs` - تحديث OnModelCreating
- `Tadaol.Application/Commands/*AiAction*.cs` - تحديث جميع الأوامر
- `Tests/Tadaol.Domain.Tests/Entities/AiActionTests.cs` - إضافة اختبارات

**الوقت المتوقع**: 2-3 ساعات  
**الأولوية**: 🔴 CRITICAL

---

### [CRITICAL-002] Account - إضافة طرق التحقق من الحدود

**الملف**: `src/Tadaol.Domain/Entities/Account.cs`

**المشكلة**:
- لا يمكن التحقق إذا كان يمكن فتح موضع جديد
- لا يوجد حساب للرصيد المتاح
- لا يوجد تتبع للخسائر اليومية

**الحل**:
```csharp
public class Account
{
    // ... الخصائص الموجودة ...
    
    // ✅ أضف هذه الطرق:
    
    /// <summary>
    /// حساب الرصيد المتاح = الرصيد - الهامش المحجوز
    /// </summary>
    public decimal GetAvailableBalance()
    {
        decimal reservedMargin = GetReservedMargin();
        return Balance - reservedMargin;
    }
    
    /// <summary>
    /// حساب إجمالي الهامش المحجوز من المراكز المفتوحة
    /// </summary>
    public decimal GetReservedMargin()
    {
        // سيتم استدعاء Database/Repository
        // مثال: return _positions.Sum(p => p.MarginUsed);
        return 0;  // مؤقتاً
    }
    
    /// <summary>
    /// عدد المراكز المفتوحة
    /// </summary>
    public int GetOpenPositionsCount()
    {
        // سيتم استدعاء Database/Repository
        return 0;  // مؤقتاً
    }
    
    /// <summary>
    /// التحقق إذا كان يمكن فتح موضع جديد
    /// </summary>
    public bool CanAddPosition(decimal positionSize)
    {
        // التحقق 1: عدد المراكز المفتوحة
        if (GetOpenPositionsCount() >= MaxOpenPositions)
            return false;
        
        // التحقق 2: حجم الموضع
        if (positionSize > MaxPositionSize)
            return false;
        
        // التحقق 3: الرصيد المتاح
        if (GetAvailableBalance() < positionSize)
            return false;
        
        // التحقق 4: حد الخسارة اليومي
        if (ExceededDailyLoss())
            return false;
        
        return true;
    }
    
    /// <summary>
    /// حساب إجمالي الخسائر اليومية
    /// </summary>
    public decimal GetDailyLoss()
    {
        // سيتم استدعاء Database/Repository
        // مثال: return _trades.Where(t => t.CreatedAt.Date == today).Sum(t => t.RealizedPnL);
        return 0;  // مؤقتاً
    }
    
    /// <summary>
    /// التحقق إذا تم تجاوز حد الخسارة اليومي
    /// </summary>
    public bool ExceededDailyLoss()
    {
        return GetDailyLoss() > DailyLossLimit;
    }
    
    /// <summary>
    /// التحقق إذا كان الحساب في حالة سليمة للتداول
    /// </summary>
    public bool IsReadyForTrading()
    {
        return IsActive && 
               Balance > 0 && 
               !ExceededDailyLoss() &&
               AiConsent;  // إذا كان متوفراً
    }
    
    /// <summary>
    /// تحديث الرصيد عند إغلاق صفقة
    /// </summary>
    public void UpdateBalance(decimal pnl)
    {
        if (Balance + pnl < 0)
            throw new InvalidOperationException("Insufficient balance");
        
        Balance += pnl;
        UpdatedAt = DateTime.UtcNow;
    }
}
```

**الملفات المتأثرة**:
- `Tadaol.Infrastructure/Persistence/Repositories/IAccountRepository.cs` - تحديث الواجهة
- `Tadaol.Infrastructure/Persistence/Repositories/AccountRepository.cs` - إضافة الاستعلامات
- `Tests/Tadaol.Domain.Tests/Entities/AccountTests.cs` - اختبار كامل

**الوقت المتوقع**: 3-4 ساعات  
**الأولوية**: 🔴 CRITICAL

---

### [CRITICAL-003] Order - إضافة التحقق من الرصيد والموضع

**الملف**: `src/Tadaol.Domain/Entities/Order.cs`

**المشكلة**:
- لا يتحقق من توفر الرصيد
- لا يتحقق من حد الموضع
- لا يتحقق من صحة السعر والكمية

**الحل**:
```csharp
public class Order
{
    // ... الخصائص الموجودة ...
    
    // ✅ تحديث المُنشئ:
    public Order(
        Guid accountId, 
        OrderType orderType, 
        Price price, 
        decimal quantity, 
        string symbol,
        string? userId = null)
    {
        if (accountId == Guid.Empty)
            throw new ArgumentException("Account ID cannot be empty");
        
        // ✅ تحقق صارم على السعر والكمية
        if (price.Value <= 0)
            throw new ArgumentException("Price must be positive");
        
        if (quantity <= 0)
            throw new ArgumentException("Quantity must be positive");
        
        if (string.IsNullOrWhiteSpace(symbol))
            throw new ArgumentException("Symbol is required");
        
        // ✅ تحقق على نطاق Limit Order
        if (orderType == OrderType.Limit && price.Value <= 0)
            throw new ArgumentException("Limit orders must have positive price");
        
        AccountId = accountId;
        OrderType = orderType;
        Price = price;
        Quantity = quantity;
        Symbol = symbol.ToUpperInvariant();
        UserId = userId;
        Status = OrderStatus.Pending;
        CreatedAt = DateTime.UtcNow;
        UpdatedAt = DateTime.UtcNow;
    }
    
    // ✅ أضف طرق التحقق:
    
    /// <summary>
    /// التحقق إذا كان يمكن تنفيذ الأمر
    /// </summary>
    public bool CanBeExecuted(Account account)
    {
        // التحقق 1: الحالة
        if (Status != OrderStatus.Pending)
            return false;
        
        // التحقق 2: الرصيد المتاح
        decimal requiredMargin = GetRequiredMargin();
        if (account.GetAvailableBalance() < requiredMargin)
            return false;
        
        // التحقق 3: حد الموضع
        if (OrderSide == OrderSide.Buy)
        {
            int openLongPositions = account.GetOpenLongPositions();  // طريقة جديدة
            if (openLongPositions >= account.MaxOpenPositions)
                return false;
        }
        
        // التحقق 4: حد الخسارة اليومي
        if (account.ExceededDailyLoss())
            return false;
        
        return true;
    }
    
    /// <summary>
    /// حساب الهامش المطلوب
    /// </summary>
    public decimal GetRequiredMargin()
    {
        return Price.Value * Quantity;
    }
    
    /// <summary>
    /// الحصول على قيمة الأمر
    /// </summary>
    public decimal GetValue()
    {
        return Price.Value * Quantity;
    }
    
    /// <summary>
    /// التحقق إذا كان الأمر معقولاً (sanity check)
    /// </summary>
    public bool IsReasonable(Account account)
    {
        // الحد الأقصى الواحد 10x من رصيد الحساب
        decimal maxAllowedValue = account.Balance * 10;
        return GetValue() <= maxAllowedValue;
    }
}
```

**الملفات المتأثرة**:
- `Tadaol.Application/Commands/PlaceOrderCommand.cs` - تحديث الأمر
- `Tests/Tadaol.Domain.Tests/Entities/OrderTests.cs` - اختبارات شاملة

**الوقت المتوقع**: 2-3 ساعات  
**الأولوية**: 🔴 CRITICAL

---

## 🟡 HIGH - التطبيق في الأسبوع الأول

### [HIGH-001] Position - حساب الربح/الخسارة تلقائياً

**الملف**: `src/Tadaol.Domain/Entities/Position.cs`

```csharp
// ✅ أضف هذه الطرق:

/// <summary>
/// حساب الربح/الخسارة غير المحقق عند سعر معين
/// </summary>
public decimal CalculateUnrealizedPnL(decimal currentPrice)
{
    if (currentPrice <= 0)
        throw new ArgumentException("Current price must be positive");
    
    if (Side == PositionSide.Long)
        return (currentPrice - EntryPrice) * Quantity;
    else
        return (EntryPrice - currentPrice) * Quantity;
}

/// <summary>
/// التحقق إذا كان الموضع فوق Stop Loss
/// </summary>
public bool IsAboveStopLoss(decimal currentPrice, decimal stopLossPercent)
{
    if (stopLossPercent < 0 || stopLossPercent > 100)
        throw new ArgumentException("Stop loss % must be 0-100");
    
    decimal stopLossPrice = EntryPrice * (1 - stopLossPercent / 100);
    return currentPrice > stopLossPrice;
}

/// <summary>
/// التحقق إذا كان الموضع فوق Take Profit
/// </summary>
public bool IsAboveTakeProfit(decimal currentPrice, decimal takeProfitPercent)
{
    if (takeProfitPercent < 0 || takeProfitPercent > 500)
        throw new ArgumentException("Take profit % must be 0-500%");
    
    decimal takeProfitPrice = EntryPrice * (1 + takeProfitPercent / 100);
    return currentPrice > takeProfitPrice;
}

/// <summary>
/// حساب نقطة التعادل
/// </summary>
public decimal GetBreakEvenPrice()
{
    return EntryPrice;
}

/// <summary>
/// الحصول على العائد المئوي
/// </summary>
public decimal GetReturnPercent(decimal currentPrice)
{
    if (EntryPrice == 0)
        return 0;
    
    decimal pnl = CalculateUnrealizedPnL(currentPrice);
    decimal investmentAmount = EntryPrice * Quantity;
    return (pnl / investmentAmount) * 100;
}
```

**الوقت المتوقع**: 1-2 ساعات  
**الأولوية**: 🟡 HIGH

---

### [HIGH-002] Trade - التحقق من الكمية والتحويل

**الملف**: `src/Tadaol.Domain/Entities/Trade.cs`

```csharp
// ✅ أضف التحقق:

public Trade(
    Guid orderId, 
    Guid accountId, 
    string symbol, 
    OrderSide side, 
    decimal quantity, 
    Price price)
{
    if (orderId == Guid.Empty)
        throw new ArgumentException("Order ID is required");
    
    if (accountId == Guid.Empty)
        throw new ArgumentException("Account ID is required");
    
    if (quantity <= 0)
        throw new ArgumentException("Quantity must be positive");
    
    if (price.Value <= 0)
        throw new ArgumentException("Price must be positive");
    
    OrderId = orderId;
    AccountId = accountId;
    Symbol = symbol.ToUpperInvariant();
    OrderSide = side;
    Quantity = quantity;
    Price = price;
    ExecutedAt = DateTime.UtcNow;
}

// ✅ أضف طرق:

public void ValidateExecutedQuantity()
{
    if (ExecutedQuantity > Quantity)
        throw new InvalidOperationException("Executed quantity cannot exceed ordered quantity");
    
    if (ExecutedQuantity <= 0)
        throw new InvalidOperationException("Executed quantity must be positive");
}

public decimal CalculateNetPnL()
{
    return RealizedPnL - Fee;
}

public bool IsProfitable()
{
    return CalculateNetPnL() > 0;
}

public decimal GetExecutionRate()
{
    if (Quantity == 0)
        return 0;
    
    return (ExecutedQuantity / Quantity) * 100;
}
```

**الوقت المتوقع**: 1-2 ساعات  
**الأولوية**: 🟡 HIGH

---

## 📋 ملخص الجدول الزمني

| رقم | المهمة | الأولوية | الساعات | الأسبوع |
|-----|-------|---------|--------|--------|
| CRITICAL-001 | AiAction توحيد | 🔴 | 2-3 | 1 |
| CRITICAL-002 | Account حدود | 🔴 | 3-4 | 1 |
| CRITICAL-003 | Order تحقق | 🔴 | 2-3 | 1 |
| HIGH-001 | Position حساب | 🟡 | 1-2 | 1 |
| HIGH-002 | Trade تحقق | 🟡 | 1-2 | 1 |
| MEDIUM | Unit Tests | 🟠 | 8-10 | 2 |
| MEDIUM | Integration | 🟠 | 4-6 | 2 |

**الإجمالي**: 22-30 ساعة عمل (3-4 أسابيع)

---

## ✅ Testing Checklist

### Unit Tests المطلوبة

```
✅ AiActionTests
   - Test constructor validation
   - Test Approve() state transition
   - Test Reject() handling
   - Test Execute() with/without approval

✅ AccountTests
   - Test CanAddPosition()
   - Test GetAvailableBalance()
   - Test GetDailyLoss()
   - Test ExceededDailyLoss()
   - Test IsReadyForTrading()

✅ OrderTests
   - Test CanBeExecuted()
   - Test GetRequiredMargin()
   - Test Fill/Cancel state transitions
   - Test IsReasonable()

✅ PositionTests
   - Test CalculateUnrealizedPnL()
   - Test IsAboveStopLoss()
   - Test IsAboveTakeProfit()
   - Test GetReturnPercent()

✅ TradeTests
   - Test ValidateExecutedQuantity()
   - Test CalculateNetPnL()
   - Test IsProfitable()
```

---

## 🎯 النتيجة المتوقعة

**قبل التحسينات**: 89/100  
**بعد التحسينات**: **95+/100** ✅

---

**آخر تحديث**: 4 ديسمبر 2025  
**المسؤول**: Team Development  
**الحالة**: جاهز للتطبيق ✅
