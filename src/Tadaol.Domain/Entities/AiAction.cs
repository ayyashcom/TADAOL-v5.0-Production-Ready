namespace Tadaol.Domain.Entities;

public class AiAction
{
    public Guid Id { get; private set; } = Guid.NewGuid();
    public Guid AccountId { get; private set; }
    public string Symbol { get; private set; } = string.Empty;
    public string SignalType { get; private set; } = string.Empty;
    public decimal Confidence { get; private set; }
    public decimal SuggestedPrice { get; private set; }
    public decimal SuggestedQuantity { get; private set; }
    public string Status { get; private set; } = "Created";
    public bool RequireHumanApproval { get; private set; } = true;
    public DateTime CreatedAt { get; private set; } = DateTime.UtcNow;
    public DateTime? ApprovedAt { get; private set; }
    public string? ApprovedBy { get; private set; }
    public string? Notes { get; private set; }
    
    // Unified properties - replacing legacy duplicates
    public string Explanation { get; private set; } = string.Empty;
    public string ModelName { get; private set; } = string.Empty;
    public DateTime? ExecutedAt { get; private set; }
    public bool IsExecuted { get; private set; } = false;
    public bool IsApproved { get; private set; } = false;

    // Navigation property (optional)
    public virtual User? User { get; private set; }

    // Parameterless constructor for EF Core
    private AiAction() { }

    // Primary constructor for AI actions
    public AiAction(Guid accountId, string symbol, string signalType, decimal confidence, decimal suggestedPrice, decimal suggestedQuantity, string explanation, string modelName, bool requireHumanApproval = true)
    {
        if (accountId == Guid.Empty)
            throw new ArgumentException("Account ID cannot be empty", nameof(accountId));
        
        if (string.IsNullOrWhiteSpace(symbol))
            throw new ArgumentException("Symbol cannot be empty", nameof(symbol));
        
        if (confidence < 0 || confidence > 1)
            throw new ArgumentException("Confidence must be between 0 and 1", nameof(confidence));
        
        if (string.IsNullOrWhiteSpace(explanation))
            throw new ArgumentException("Explanation cannot be empty", nameof(explanation));
        
        if (string.IsNullOrWhiteSpace(modelName))
            throw new ArgumentException("Model name cannot be empty", nameof(modelName));

        AccountId = accountId;
        Symbol = symbol;
        SignalType = signalType;
        Confidence = confidence;
        SuggestedPrice = suggestedPrice;
        SuggestedQuantity = suggestedQuantity;
        RequireHumanApproval = requireHumanApproval;
        Explanation = explanation;
        ModelName = modelName;
    }

    // Constructor for AI actions with type (for backward compatibility)
    public AiAction(Guid accountId, string symbol, AiActionType type, decimal confidence, decimal suggestedPrice, decimal suggestedQuantity, string explanation, string modelName, bool requireHumanApproval = true)
        : this(accountId, symbol, type.ToString(), confidence, suggestedPrice, suggestedQuantity, explanation, modelName, requireHumanApproval)
    {
    }

    // Methods
    public void Approve(string approvedBy, string? notes = null)
    {
        if (IsApproved)
            throw new InvalidOperationException("AI Action is already approved");
        
        IsApproved = true;
        Status = "Approved";
        ApprovedAt = DateTime.UtcNow;
        ApprovedBy = approvedBy;
        Notes = notes;
    }

    public void Execute()
    {
        if (IsExecuted)
            throw new InvalidOperationException("AI Action is already executed");
        
        IsExecuted = true;
        ExecutedAt = DateTime.UtcNow;
        Status = "Executed";
    }

    public bool IsHighConfidence()
    {
        return Confidence >= 0.85m; // From vision: Score > 0.85
    }

    public bool IsHighConfidenceScore()
    {
        return Confidence >= 0.85m; // From vision: Score > 0.85
    }
}

public enum AiActionType
{
    Recommendation,
    SemiAutomated,
    FullAuto
}
