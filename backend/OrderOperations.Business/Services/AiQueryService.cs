using Microsoft.Extensions.Configuration;
using OrderOperations.Common.DTOs;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace OrderOperations.API.Services;

public interface IAiQueryService
{
    Task<AiQueryResponse> QueryAsync(AiQueryRequest request, CancellationToken cancellationToken = default);
}

public sealed class AiQueryServiceException : Exception
{
    public int StatusCode { get; }

    public AiQueryServiceException(int statusCode, string message) : base(message)
    {
        StatusCode = statusCode;
    }
}

public class AiQueryService : IAiQueryService
{
    private readonly HttpClient _httpClient;
    private readonly IConfiguration _configuration;

    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true,
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull
    };

    public AiQueryService(HttpClient httpClient, IConfiguration configuration)
    {
        _httpClient = httpClient;
        _configuration = configuration;
    }

    public async Task<AiQueryResponse> QueryAsync(AiQueryRequest request, CancellationToken cancellationToken = default)
    {
        var apiKey = _configuration["AiBackend:InternalApiKey"];
        if (string.IsNullOrWhiteSpace(apiKey))
        {
            throw new InvalidOperationException("AiBackend:InternalApiKey is not configured.");
        }

        using var message = new HttpRequestMessage(HttpMethod.Post, "query")
        {
            Content = JsonContent.Create(new
            {
                question = request.Question,
                context = request.Context
            }, options: JsonOptions)
        };
        message.Headers.Add("X-Internal-API-Key", apiKey);

        HttpResponseMessage response;
        try
        {
            response = await _httpClient.SendAsync(message, cancellationToken);
        }
        catch (TaskCanceledException) when (!cancellationToken.IsCancellationRequested)
        {
            throw new AiQueryServiceException(
                (int)HttpStatusCode.GatewayTimeout,
                "AI backend timed out while processing the query."
            );
        }
        catch (HttpRequestException ex)
        {
            throw new AiQueryServiceException(
                (int)HttpStatusCode.BadGateway,
                $"AI backend request failed: {ex.Message}"
            );
        }

        using (response)
        {
            if (!response.IsSuccessStatusCode)
            {
                var backendError = await ReadBackendErrorAsync(response, cancellationToken);
                throw new AiQueryServiceException((int)response.StatusCode, backendError);
            }

            var result = await response.Content.ReadFromJsonAsync<AiQueryResponse>(JsonOptions, cancellationToken);
            if (result is null)
            {
                throw new AiQueryServiceException((int)HttpStatusCode.BadGateway, "AI backend returned an empty response.");
            }

            return result;
        }
    }

    private static async Task<string> ReadBackendErrorAsync(HttpResponseMessage response, CancellationToken cancellationToken)
    {
        var body = await response.Content.ReadAsStringAsync(cancellationToken);
        if (string.IsNullOrWhiteSpace(body))
        {
            return $"AI backend call failed with status {(int)response.StatusCode}.";
        }

        try
        {
            var parsed = JsonSerializer.Deserialize<FastApiError>(body, JsonOptions);
            if (!string.IsNullOrWhiteSpace(parsed?.Detail))
            {
                return parsed.Detail;
            }
        }
        catch
        {
            // If parsing fails, return raw body below.
        }

        return body;
    }

    private sealed class FastApiError
    {
        public string? Detail { get; set; }
    }
}