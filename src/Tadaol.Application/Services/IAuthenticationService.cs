using Tadaol.Application.DTOs;

namespace Tadaol.Application.Services
{
    /// <summary>
    /// Authentication service interface for TADAOL platform
    /// </summary>
    public interface IAuthenticationService
    {
        Task<AuthResponseDto> LoginAsync(LoginRequestDto request);
        Task<AuthResponseDto> RegisterAsync(RegisterRequestDto request);
        Task<bool> ValidateTokenAsync(string token);
        Task<UserDto?> GetUserFromTokenAsync(string token);
    }
}
