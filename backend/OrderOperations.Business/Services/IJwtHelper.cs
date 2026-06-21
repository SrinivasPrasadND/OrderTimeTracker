using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

/// <summary>Abstraction for JWT token generation.</summary>
public interface IJwtHelper
{
    string GenerateToken(User user);
}
