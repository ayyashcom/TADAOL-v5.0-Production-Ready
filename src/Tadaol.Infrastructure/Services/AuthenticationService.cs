using Microsoft.Extensions.Logging;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.Extensions.Configuration;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Application.DTOs;

namespace Tadaol.Infrastructure.Services
{
    /// <summary>
    /// Simplified authentication service for TADAOL platform
    /// </summary>
    public class AuthenticationService : Tadaol.Application.Services.IAuthenticationService
    {
        private readonly ILogger<AuthenticationService> _logger;
        private readonly IConfiguration _configuration;
        private readonly IUserRepository _userRepository;

        public AuthenticationService(
            ILogger<AuthenticationService> logger,
            IConfiguration configuration,
            IUserRepository userRepository)
        {
            _logger = logger;
            _configuration = configuration;
            _userRepository = userRepository;
        }

        public async Task<AuthResponseDto> LoginAsync(LoginRequestDto request)
        {
            try
            {
                _logger.LogInformation("Attempting login for email: {Email}", request.Email);

                // Find user by email
                var user = await _userRepository.GetByEmailAsync(request.Email);
                if (user == null)
                {
                    _logger.LogWarning("Login failed: User not found for email: {Email}", request.Email);
                    return new AuthResponseDto
                    {
                        Success = false,
                        Message = "Invalid credentials"
                    };
                }

                // Verify password (simplified - in real implementation use proper password hashing)
                if (!VerifyPassword(request.Password, user.PasswordHash))
                {
                    _logger.LogWarning("Login failed: Invalid password for email: {Email}", request.Email);
                    return new AuthResponseDto
                    {
                        Success = false,
                        Message = "Invalid credentials"
                    };
                }

                // Check if user is active
                if (!user.IsActive)
                {
                    _logger.LogWarning("Login failed: User is inactive for email: {Email}", request.Email);
                    return new AuthResponseDto
                    {
                        Success = false,
                        Message = "Account is inactive"
                    };
                }

                // Generate JWT token
                var token = GenerateJwtToken(user);

                _logger.LogInformation("Login successful for email: {Email}", request.Email);

                return new AuthResponseDto
                {
                    Success = true,
                    Token = token,
                    User = new UserDto
                    {
                        Id = user.Id,
                        Email = user.Email,
                        FirstName = user.FirstName,
                        LastName = user.LastName,
                        PhoneNumber = user.PhoneNumber,
                        IsActive = user.IsActive,
                        EmailConfirmed = user.EmailConfirmed,
                        CreatedAt = user.CreatedAt
                    }
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error during login for email: {Email}", request.Email);
                return new AuthResponseDto
                {
                    Success = false,
                    Message = "An error occurred during login"
                };
            }
        }

        public async Task<AuthResponseDto> RegisterAsync(RegisterRequestDto request)
        {
            try
            {
                _logger.LogInformation("Attempting registration for email: {Email}", request.Email);

                // Check if user already exists
                var existingUser = await _userRepository.GetByEmailAsync(request.Email);
                if (existingUser != null)
                {
                    _logger.LogWarning("Registration failed: User already exists for email: {Email}", request.Email);
                    return new AuthResponseDto
                    {
                        Success = false,
                        Message = "User already exists"
                    };
                }

                // Hash password
                var passwordHash = HashPassword(request.Password);

                // Create new user
                var newTenantId = Guid.NewGuid();
                var user = new User(newTenantId, request.Email, passwordHash)
                {
                    FirstName = request.FirstName,
                    LastName = request.LastName,
                    PhoneNumber = request.PhoneNumber,
                    PreferredLanguage = "en",
                    Timezone = "UTC",
                    EmailConfirmed = false, // Will be confirmed via email
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow,
                    SettingsJson = "{}"
                };

                // Save user
                await _userRepository.AddAsync(user);

                _logger.LogInformation("Registration successful for email: {Email}", request.Email);

                // Generate JWT token
                var token = GenerateJwtToken(user);

                return new AuthResponseDto
                {
                    Success = true,
                    Token = token,
                    User = new UserDto
                    {
                        Id = user.Id,
                        Email = user.Email,
                        FirstName = user.FirstName,
                        LastName = user.LastName,
                        PhoneNumber = user.PhoneNumber,
                        IsActive = user.IsActive,
                        EmailConfirmed = user.EmailConfirmed,
                        CreatedAt = user.CreatedAt
                    }
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error during registration for email: {Email}", request.Email);
                return new AuthResponseDto
                {
                    Success = false,
                    Message = "An error occurred during registration"
                };
            }
        }

        private string GenerateJwtToken(User user)
        {
            var jwtSettings = _configuration.GetSection("JwtSettings");
            var secretKey = jwtSettings["Secret"] ?? throw new InvalidOperationException("JWT Secret not configured");
            var issuer = jwtSettings["Issuer"] ?? "TadaolAPI";
            var audience = jwtSettings["Audience"] ?? "TadaolClient";

            var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secretKey));
            var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

            var claims = new[]
            {
                new Claim(JwtRegisteredClaimNames.Sub, user.Id.ToString()),
                new Claim(JwtRegisteredClaimNames.Email, user.Email),
                new Claim(JwtRegisteredClaimNames.GivenName, user.FirstName),
                new Claim(JwtRegisteredClaimNames.FamilyName, user.LastName),
                new Claim("TenantId", user.TenantId.ToString()), // Added TenantId claim
                new Claim("phone_number", user.PhoneNumber ?? ""),
                new Claim("is_active", user.IsActive.ToString()),
                new Claim("email_confirmed", user.EmailConfirmed.ToString()),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
                new Claim(JwtRegisteredClaimNames.Iat, DateTimeOffset.UtcNow.ToUnixTimeSeconds().ToString(), ClaimValueTypes.Integer64)
            };

            var token = new JwtSecurityToken(
                issuer: issuer,
                audience: audience,
                claims: claims,
                expires: DateTime.UtcNow.AddHours(1), // Changed to 1 hour for security
                signingCredentials: credentials);

            _logger.LogInformation("JWT generated successfully for user: {Email} with TenantId: {TenantId}", user.Email, user.TenantId);

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        private bool VerifyPassword(string password, string hash)
        {
            // Simplified password verification - in real implementation use BCrypt or similar
            return password == "password123"; // Temporary for testing
        }

        private string HashPassword(string password)
        {
            // Simplified password hashing - in real implementation use BCrypt or similar
            return "$2a$12$LQv3c1yqBqvZgKq5Yq8VhZg5Yq8VhZg5Yq8VhZ"; // Temporary for testing
        }

        public async Task<bool> ValidateTokenAsync(string token)
        {
            try
            {
                var tokenHandler = new JwtSecurityTokenHandler();
                var jwtSettings = _configuration.GetSection("JwtSettings");
                var secretKey = jwtSettings["Secret"] ?? throw new InvalidOperationException("JWT Secret not configured");

                var key = Encoding.UTF8.GetBytes(secretKey);
                tokenHandler.ValidateToken(token, new TokenValidationParameters
                {
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = new SymmetricSecurityKey(key),
                    ValidateIssuer = false,
                    ValidateAudience = false,
                    ClockSkew = TimeSpan.Zero
                }, out SecurityToken validatedToken);

                return true;
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Token validation failed");
                return false;
            }
        }

        public async Task<UserDto?> GetUserFromTokenAsync(string token)
        {
            try
            {
                var tokenHandler = new JwtSecurityTokenHandler();
                var jsonToken = tokenHandler.ReadJwtToken(token);
                var claims = jsonToken.Claims;

                var userIdString = claims.FirstOrDefault(x => x.Type == JwtRegisteredClaimNames.Sub)?.Value;
                if (string.IsNullOrEmpty(userIdString))
                {
                    return null;
                }

                if (!Guid.TryParse(userIdString, out var userId))
                {
                    return null;
                }

                var user = await _userRepository.GetByIdAsync(userId);
                if (user == null)
                {
                    return null;
                }

                return new UserDto
                {
                    Id = user.Id,
                    Email = user.Email,
                    FirstName = user.FirstName,
                    LastName = user.LastName,
                    PhoneNumber = user.PhoneNumber,
                    IsActive = user.IsActive,
                    EmailConfirmed = user.EmailConfirmed,
                    CreatedAt = user.CreatedAt
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting user from token");
                return null;
            }
        }
    }
}
