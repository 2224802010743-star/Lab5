using Lab5_TodoAPI.DTOs;
using Lab5_TodoAPI.Models;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using MongoDB.Driver;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;

namespace Lab5_TodoAPI.Services
{
    public interface IAuthService
    {
        Task<AuthResultDto> RegisterAsync(RegisterDto dto);
        Task<AuthResultDto> LoginAsync(LoginDto dto);
    }

    public class AuthService : IAuthService
    {
        private readonly IMongoCollection<User> _users;
        private readonly JwtSettings _jwtSettings;

        public AuthService(IMongoDatabase db, IOptions<JwtSettings> jwtOptions)
        {
            _users       = db.GetCollection<User>("users");
            _jwtSettings = jwtOptions.Value;
        }

        public async Task<AuthResultDto> RegisterAsync(RegisterDto dto)
        {
            // Check if email already exists
            var existing = await _users.Find(u => u.Email == dto.Email).FirstOrDefaultAsync();
            if (existing != null)
                return new AuthResultDto { Success = false, Message = "Email already registered" };

            var user = new User
            {
                Username     = dto.Username,
                Email        = dto.Email,
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password)
            };

            await _users.InsertOneAsync(user);
            return new AuthResultDto { Success = true, Message = "User registered successfully" };
        }

        public async Task<AuthResultDto> LoginAsync(LoginDto dto)
        {
            var user = await _users.Find(u => u.Email == dto.Email).FirstOrDefaultAsync();
            if (user == null || !BCrypt.Net.BCrypt.Verify(dto.Password, user.PasswordHash))
                return new AuthResultDto { Success = false, Message = "Invalid email or password" };

            var token = GenerateJwtToken(user);
            return new AuthResultDto { Success = true, Token = token, Message = "Login successful" };
        }

        private string GenerateJwtToken(User user)
        {
            var key   = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_jwtSettings.SecretKey));
            var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

            var claims = new[]
            {
                new Claim(ClaimTypes.NameIdentifier, user.Id),
                new Claim(ClaimTypes.Email, user.Email),
                new Claim(ClaimTypes.Name, user.Username)
            };

            var token = new JwtSecurityToken(
                issuer:             _jwtSettings.Issuer,
                audience:           _jwtSettings.Audience,
                claims:             claims,
                expires:            DateTime.UtcNow.AddDays(_jwtSettings.ExpiryDays),
                signingCredentials: creds
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }
    }
}
