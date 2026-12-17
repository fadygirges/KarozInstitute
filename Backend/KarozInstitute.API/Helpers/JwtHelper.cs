// ============================================================
// Helpers/JwtHelper.cs - محدّث مع Phone + AdminLevelIds claims
// ============================================================

using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;
using KarozInstitute.API.Models;

namespace KarozInstitute.API.Helpers;

public interface IJwtHelper
{
    string GenerateToken(User user);
    string GenerateTokenWithLevels(User user, List<int> adminLevelIds);
}

public class JwtHelper : IJwtHelper
{
    private readonly IConfiguration _config;
    public JwtHelper(IConfiguration config) => _config = config;

    public string GenerateToken(User user)
        => GenerateTokenWithLevels(user, new List<int>());

    public string GenerateTokenWithLevels(User user, List<int> adminLevelIds)
    {
        var jwtSettings = _config.GetSection("JwtSettings");
        var secretKey = jwtSettings["SecretKey"] ?? throw new Exception("JWT SecretKey غير موجود");
        var issuer = jwtSettings["Issuer"] ?? "KarozInstitute";
        var audience = jwtSettings["Audience"] ?? "KarozApp";
        var expireMinutes = int.Parse(jwtSettings["ExpiryMinutes"] ?? "1440");

        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secretKey));
        var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new List<Claim>
        {
            new(ClaimTypes.NameIdentifier, user.Id.ToString()),
            new(ClaimTypes.Name,           user.FullName),
            new(ClaimTypes.Role,           user.Role),
            new("UserId",                  user.Id.ToString()),
            new("Phone",                   user.Phone),
        };

        // Email للتوافق مع الكود القديم
        if (!string.IsNullOrEmpty(user.Email))
            claims.Add(new Claim(ClaimTypes.Email, user.Email));

        if (user.Student != null)
            claims.Add(new Claim("StudentId", user.Student.Id.ToString()));

        // مراحل الأدمن
        foreach (var levelId in adminLevelIds)
            claims.Add(new Claim("AdminLevelId", levelId.ToString()));

        var token = new JwtSecurityToken(
            issuer: issuer,
            audience: audience,
            claims: claims,
            expires: DateTime.UtcNow.AddMinutes(expireMinutes),
            signingCredentials: credentials
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}
