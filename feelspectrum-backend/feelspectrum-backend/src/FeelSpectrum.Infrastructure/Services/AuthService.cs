using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using FeelSpectrum.Core.DTOs;
using FeelSpectrum.Core.Interfaces;
using FeelSpectrum.Infrastructure.Persistence;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;

namespace FeelSpectrum.Infrastructure.Services;

public class AuthService : IAuthService
{
    private readonly UserManager<AppUser> _users;
    private readonly IConfiguration _cfg;

    public AuthService(UserManager<AppUser> users, IConfiguration cfg)
    {
        _users = users;
        _cfg = cfg;
    }

    public async Task<AuthResponse> RegisterAsync(RegisterRequest req)
    {
        var user = new AppUser
        {
            UserName = req.Email,
            Email = req.Email,
            DisplayName = req.DisplayName
        };

        var result = await _users.CreateAsync(user, req.Password);
        if (!result.Succeeded)
            throw new InvalidOperationException(string.Join(", ", result.Errors.Select(e => e.Description)));

        return new AuthResponse(GenerateToken(user), user.Id, user.Email!, user.DisplayName);
    }

    public async Task<AuthResponse> LoginAsync(LoginRequest req)
    {
        var user = await _users.FindByEmailAsync(req.Email)
            ?? throw new UnauthorizedAccessException("Неверный email или пароль");

        if (!await _users.CheckPasswordAsync(user, req.Password))
            throw new UnauthorizedAccessException("Неверный email или пароль");

        return new AuthResponse(GenerateToken(user), user.Id, user.Email!, user.DisplayName);
    }

    private string GenerateToken(AppUser user)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_cfg["Jwt:Secret"]!));
        var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, user.Id),
            new Claim(ClaimTypes.Email, user.Email!),
            new Claim("displayName", user.DisplayName),
        };

        var token = new JwtSecurityToken(
            issuer: _cfg["Jwt:Issuer"],
            audience: _cfg["Jwt:Audience"],
            claims: claims,
            expires: DateTime.UtcNow.AddDays(30),
            signingCredentials: creds
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}
