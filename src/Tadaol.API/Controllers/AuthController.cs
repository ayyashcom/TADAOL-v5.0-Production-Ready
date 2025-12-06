using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using System.Data;

namespace Tadaol.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AuthController : ControllerBase
    {
        private readonly IConfiguration _configuration;
        
        public AuthController(IConfiguration configuration)
        {
            _configuration = configuration;
        }

        [HttpPost("register")]
        public IActionResult Register([FromBody] RegisterRequestDto request)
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
                                    return Ok(new RegisterResponseDto
                                    {
                                        Success = true,
                                        UserId = Guid.Parse(reader["UserId"].ToString()),
                                        TenantId = Guid.Parse(reader["TenantId"].ToString()),
                                        AccountId = Guid.Parse(reader["AccountId"].ToString()),
                                        Email = reader.GetString(reader.GetOrdinal("Email")),
                                        FullName = reader.GetString(reader.GetOrdinal("FullName")),
                                        Role = reader.GetString(reader.GetOrdinal("Role")),
                                        Message = reader.GetString(reader.GetOrdinal("Message"))
                                    });
                                }
                                else
                                {
                                    return BadRequest(new RegisterResponseDto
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
        public IActionResult Login([FromBody] LoginRequestDto request)
        {
            try
            {
                Console.WriteLine("=== LOGIN ATTEMPT START ===");
                Console.WriteLine($"Email: {request.Email}");
                Console.WriteLine($"Current Thread: {Thread.CurrentThread.ManagedThreadId}");
                Console.WriteLine($"StackTrace: {Environment.StackTrace}");
                Console.WriteLine($"Login attempt for user: {request.Email}");
                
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
                                var userId = Guid.Parse(reader.GetString(reader.GetOrdinal("Id")));
                                var email = reader.GetString(reader.GetOrdinal("Email"));
                                var passwordHash = reader.GetString(reader.GetOrdinal("PasswordHash"));
                                Guid tenantId = Guid.Empty;
                                
                                Console.WriteLine("TenantId parsing started...");
                                try
                                {
                                    if (!reader.IsDBNull(reader.GetOrdinal("TenantId")))
                                    {
                                        var tenantIdValue = reader["TenantId"];
                                        if (tenantIdValue != null && tenantIdValue != DBNull.Value)
                                        {
                                            tenantId = Guid.Parse(tenantIdValue.ToString());
                                            Console.WriteLine($"TenantId parsed successfully: {tenantId}");
                                        }
                                        else
                                        {
                                            Console.WriteLine("TenantId is null or DBNull");
                                        }
                                    }
                                    else
                                    {
                                        Console.WriteLine("TenantId is DbNull");
                                    }
                                }
                                catch (Exception ex)
                                {
                                    Console.WriteLine($"TenantId parsing failed: {ex.Message}");
                                    tenantId = Guid.Empty;
                                }
                                
                                // Simple password check for now - in production use proper verification
                                if (VerifyPassword(request.Password, passwordHash))
                                {
                                    // Generate simple JWT-like token for testing
                                    var token = Convert.ToBase64String(System.Text.Encoding.UTF8.GetBytes($"{userId}:{tenantId}:{DateTime.UtcNow.AddHours(1):O}"));
                                    
                                    Console.WriteLine($"JWT issued successfully for user: {email}");
                                    
                                    return Ok(new LoginResponseDto
                                    {
                                        Success = true,
                                        Token = token,
                                        UserId = userId,
                                        Email = email,
                                        TenantId = tenantId,
                                        ExpiresIn = 3600
                                    });
                                }
                                else
                                {
                                    Console.WriteLine("Password verification failed");
                                }
                            }
                            else
                            {
                                Console.WriteLine("User not found in database");
                            }
                        }
                    }
                }
                
                return Unauthorized(new { error = "Invalid credentials", message = "Email or password is incorrect" });
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Login failed with exception: {ex.Message}");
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

    public class RegisterRequestDto
    {
        public string Email { get; set; }
        public string Password { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Role { get; set; }
    }

    public class RegisterResponseDto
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

    public class LoginRequestDto
    {
        public string Email { get; set; }
        public string Password { get; set; }
    }

    public class LoginResponseDto
    {
        public bool Success { get; set; }
        public string Token { get; set; }
        public Guid UserId { get; set; }
        public string Email { get; set; }
        public Guid TenantId { get; set; }
        public int ExpiresIn { get; set; }
    }
}
