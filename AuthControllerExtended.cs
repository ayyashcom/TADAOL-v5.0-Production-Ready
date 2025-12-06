using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using System.Data;

namespace Tadaol.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AuthControllerExtended : ControllerBase
    {
        private readonly IConfiguration _configuration;
        
        public AuthControllerExtended(IConfiguration configuration)
        {
            _configuration = configuration;
        }

        [HttpPost("register")]
        public IActionResult Register([FromBody] RegisterRequest request)
        {
            try
            {
                var connectionString = _configuration.GetConnectionString("DefaultConnection");
                using (var connection = new SqlConnection(connectionString))
                {
                    connection.Open();
                    
                    using (var command = new SqlCommand("sp_RegisterUser", connection))
                    {
                        command.CommandType = CommandType.StoredProcedure;
                        
                        command.Parameters.AddWithValue("@Email", request.Email);
                        command.Parameters.AddWithValue("@Password", request.Password);
                        command.Parameters.AddWithValue("@FirstName", request.FirstName);
                        command.Parameters.AddWithValue("@LastName", request.LastName);
                        command.Parameters.AddWithValue("@Role", request.Role ?? "Trader");
                        
                        using (var reader = command.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                bool success = reader.GetBoolean(reader.GetOrdinal("Success"));
                                
                                if (success)
                                {
                                    return Ok(new RegisterResponse
                                    {
                                        Success = true,
                                        UserId = reader.GetGuid(reader.GetOrdinal("UserId")),
                                        TenantId = reader.GetGuid(reader.GetOrdinal("TenantId")),
                                        AccountId = reader.GetGuid(reader.GetOrdinal("AccountId")),
                                        Email = reader.GetString(reader.GetOrdinal("Email")),
                                        FullName = reader.GetString(reader.GetOrdinal("FullName")),
                                        Role = reader.GetString(reader.GetOrdinal("Role")),
                                        Message = reader.GetString(reader.GetOrdinal("Message"))
                                    });
                                }
                                else
                                {
                                    return BadRequest(new RegisterResponse
                                    {
                                        Success = false,
                                        Email = reader.GetString(reader.GetOrdinal("Email")),
                                        Message = reader.GetString(reader.GetOrdinal("Message"))
                                    });
                                }
                            }
                        }
                    }
                }
                
                return BadRequest(new { error = "Registration failed", message = "Unknown error occurred" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = "Registration failed", message = ex.Message });
            }
        }

        [HttpPost("login")]
        public IActionResult Login([FromBody] LoginRequest request)
        {
            try
            {
                var connectionString = _configuration.GetConnectionString("DefaultConnection");
                using (var connection = new SqlConnection(connectionString))
                {
                    connection.Open();
                    
                    using (var command = new SqlCommand("SELECT Id, Email, PasswordHash, TenantId FROM Users WHERE Email = @Email", connection))
                    {
                        command.Parameters.AddWithValue("@Email", request.Email);
                        
                        using (var reader = command.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                var userId = reader.GetGuid(reader.GetOrdinal("Id"));
                                var email = reader.GetString(reader.GetOrdinal("Email"));
                                var passwordHash = reader.GetString(reader.GetOrdinal("PasswordHash"));
                                var tenantId = reader.GetGuid(reader.GetOrdinal("TenantId"));
                                
                                // Simple password check for now - in production use proper verification
                                if (VerifyPassword(request.Password, passwordHash))
                                {
                                    // Generate simple JWT-like token for testing
                                    var token = Convert.ToBase64String(System.Text.Encoding.UTF8.GetBytes($"{userId}:{tenantId}:{DateTime.UtcNow.AddHours(1):O}"));
                                    
                                    return Ok(new LoginResponse
                                    {
                                        Success = true,
                                        Token = token,
                                        UserId = userId,
                                        Email = email,
                                        TenantId = tenantId,
                                        ExpiresIn = 3600
                                    });
                                }
                            }
                        }
                    }
                }
                
                return Unauthorized(new { error = "Invalid credentials", message = "Email or password is incorrect" });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = "Login failed", message = ex.Message });
            }
        }

        private bool VerifyPassword(string password, string storedHash)
        {
            try
            {
                // For now, simple comparison since we know passwords were stored as plain text initially
                // In production, this should use proper password hashing verification
                if (storedHash == password || storedHash.Length < 50)
                {
                    return password == storedHash;
                }
                
                // For hashed passwords, we'll need proper verification
                // For now, return false to force proper password reset
                return false;
            }
            catch
            {
                return false;
            }
        }
    }

    public class RegisterRequest
    {
        public string Email { get; set; }
        public string Password { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Role { get; set; }
    }

    public class RegisterResponse
    {
        public bool Success { get; set; }
        public Guid? UserId { get; set; }
        public Guid? TenantId { get; set; }
        public Guid? AccountId { get; set; }
        public string Email { get; set; }
        public string FullName { get; set; }
        public string Role { get; set; }
        public string Message { get; set; }
    }

    public class LoginRequest
    {
        public string Email { get; set; }
        public string Password { get; set; }
    }

    public class LoginResponse
    {
        public bool Success { get; set; }
        public string Token { get; set; }
        public Guid UserId { get; set; }
        public string Email { get; set; }
        public Guid TenantId { get; set; }
        public int ExpiresIn { get; set; }
    }
}
