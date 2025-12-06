namespace Tadaol.Domain.Enums;

/// <summary>
/// User role enumeration for authorization
/// </summary>
public enum UserRoleType
{
    /// <summary>
    /// System administrator with full access
    /// </summary>
    Admin = 0,

    /// <summary>
    /// Risk manager who can manage risk settings
    /// </summary>
    RiskManager = 1,

    /// <summary>
    /// Portfolio manager who can manage portfolios
    /// </summary>
    PortfolioManager = 2,

    /// <summary>
    /// Market analyst who can view and analyze markets
    /// </summary>
    MarketAnalyst = 3,

    /// <summary>
    /// Regular trader with basic trading permissions
    /// </summary>
    Trader = 4,

    /// <summary>
    /// Viewer with read-only access
    /// </summary>
    Viewer = 5
}
