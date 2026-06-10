using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using FeelSpectrum.Core.DTOs;
using FeelSpectrum.Core.Interfaces;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging;

namespace FeelSpectrum.Infrastructure.Services;

public class LlmService : ILlmService
{
    private readonly HttpClient _http;
    private readonly IConfiguration _cfg;
    private readonly ILogger<LlmService> _log;
    private readonly string _model;
    private readonly string _baseUrl;

    public LlmService(HttpClient http, IConfiguration cfg, ILogger<LlmService> log)
    {
        _http = http;
        _cfg = cfg;
        _log = log;
        _model = cfg["Llm:Model"] ?? "claude-sonnet-4-20250514";
        _baseUrl = cfg["Llm:BaseUrl"] ?? "https://api.anthropic.com";
    }

    // ─── Start a new session ────────────────────────────────────────────────

    public async Task<SendMessageResponse> StartSessionAsync(string bodyInfo, string context)
    {
        var system = BuildSystemPrompt(bodyInfo, context);
        var messages = new[]
        {
            new LlmMessage("user", "Начни диалог. Поприветствуй меня и задай первый уточняющий вопрос.")
        };
        return await CallLlmAsync(system, messages);
    }

    // ─── Continue dialog ────────────────────────────────────────────────────

    public async Task<SendMessageResponse> SendMessageAsync(
        Guid sessionId, string userText, string systemContext)
    {
        // systemContext contains serialized history as JSON
        var history = JsonSerializer.Deserialize<List<LlmMessage>>(systemContext,
                          new JsonSerializerOptions { PropertyNameCaseInsensitive = true })
                      ?? new List<LlmMessage>();

        var system = BuildContinuePrompt();
        return await CallLlmAsync(system, history.ToArray());
    }

    // ─── Force finish ───────────────────────────────────────────────────────

    public async Task<FinishSessionResponse?> ForceFinishAsync(
        Guid sessionId, string bodyInfo, string context, List<MessageDto> history)
    {
        var msgs = history
            .Select(m => new LlmMessage(m.Role == "Bot" ? "assistant" : "user", m.Content))
            .ToList();
        msgs.Add(new LlmMessage("user", "Подведи итог нашего разговора и дай финальный спектр эмоций."));

        var system = BuildFinishPrompt(bodyInfo, context);
        var resp = await CallLlmAsync(system, msgs.ToArray());

        if (resp.Spectrum == null) return null;

        return new FinishSessionResponse(
            sessionId,
            resp.Summary ?? "Сессия завершена.",
            DetermineWeather(resp.Spectrum),
            resp.Spectrum,
            history,
            DateTime.UtcNow
        );
    }

    // ─── Core HTTP call ─────────────────────────────────────────────────────

    private async Task<SendMessageResponse> CallLlmAsync(string system, LlmMessage[] messages)
    {
        var isAnthropic = _baseUrl.Contains("anthropic.com");

        object requestBody = isAnthropic
            ? new AnthropicRequest(_model, 1000, system, messages)
            : new OpenAiRequest(_model, BuildOpenAiMessages(system, messages));

        var json = JsonSerializer.Serialize(requestBody, new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower,
            DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull
        });

        var req = new HttpRequestMessage(HttpMethod.Post,
            isAnthropic ? $"{_baseUrl}/v1/messages" : $"{_baseUrl}/v1/chat/completions");

        req.Content = new StringContent(json, Encoding.UTF8, "application/json");

        if (isAnthropic)
        {
            req.Headers.Add("x-api-key", _cfg["Llm:ApiKey"]);
            req.Headers.Add("anthropic-version", "2023-06-01");
        }

        try
        {
            var res = await _http.SendAsync(req);
            var raw = await res.Content.ReadAsStringAsync();

            if (!res.IsSuccessStatusCode)
            {
                _log.LogError("LLM error {status}: {body}", res.StatusCode, raw);
                return Fallback("Извини, у меня небольшие затруднения. Попробуй ещё раз.");
            }

            var text = isAnthropic ? ExtractAnthropicText(raw) : ExtractOpenAiText(raw);
            return ParseLlmResponse(text);
        }
        catch (Exception ex)
        {
            _log.LogError(ex, "LLM call failed");
            return Fallback("Связь с навигатором прервалась. Попробуй снова.");
        }
    }

    // ─── Response parsing ───────────────────────────────────────────────────

    private SendMessageResponse ParseLlmResponse(string raw)
    {
        try
        {
            var cleaned = raw.Replace("```json", "").Replace("```", "").Trim();
            var doc = JsonDocument.Parse(cleaned);
            var root = doc.RootElement;

            var message = root.TryGetProperty("message", out var m) ? m.GetString() ?? "" : raw;
            var options = root.TryGetProperty("options", out var o)
                ? o.EnumerateArray().Select(x => x.GetString() ?? "").ToList()
                : new List<string>();
            var isFinished = root.TryGetProperty("isFinished", out var f) && f.GetBoolean();
            var confidence = root.TryGetProperty("confidence", out var c) ? c.GetDouble() : 0.5;
            var summary = root.TryGetProperty("summary", out var s) ? s.GetString() : null;

            List<EmotionDto>? spectrum = null;
            if (root.TryGetProperty("spectrum", out var sp) && sp.ValueKind == JsonValueKind.Array)
            {
                spectrum = sp.EnumerateArray().Select(e => new EmotionDto(
                    e.TryGetProperty("emotion", out var en) ? en.GetString() ?? "" : "",
                    e.TryGetProperty("percentage", out var pct) ? pct.GetInt32() : 0,
                    e.TryGetProperty("color", out var col) ? col.GetString() ?? "#7c5cbf" : "#7c5cbf"
                )).ToList();
            }

            return new SendMessageResponse(message, options, isFinished, confidence, spectrum, summary);
        }
        catch (Exception ex)
        {
            _log.LogWarning(ex, "Failed to parse LLM JSON, raw: {raw}", raw);
            return new SendMessageResponse(raw, new List<string>(), false, 0.3, null, null);
        }
    }

    private string ExtractAnthropicText(string raw)
    {
        var doc = JsonDocument.Parse(raw);
        return doc.RootElement
            .GetProperty("content")
            .EnumerateArray()
            .Where(b => b.TryGetProperty("type", out var t) && t.GetString() == "text")
            .Select(b => b.GetProperty("text").GetString() ?? "")
            .FirstOrDefault() ?? "";
    }

    private string ExtractOpenAiText(string raw)
    {
        var doc = JsonDocument.Parse(raw);
        return doc.RootElement
            .GetProperty("choices")[0]
            .GetProperty("message")
            .GetProperty("content")
            .GetString() ?? "";
    }

    // ─── Prompt builders ─────────────────────────────────────────────────────

    private static string BuildSystemPrompt(string bodyInfo, string context) => $$"""
        Ты — эмпатичный навигатор чувств «Спектр». Твоя задача — помочь пользователю исследовать свои эмоции.

        Данные о пользователе:
        - Телесные ощущения: {{bodyInfo}}
        - Контекст: {{context}}

        Правила:
        1. Веди 3–5 реплик диалога, постепенно углубляясь в эмоции
        2. Задавай один уточняющий вопрос за раз
        3. Говори тепло, без осуждения, на «ты»
        4. Предлагай 2–4 коротких варианта ответа в поле options
        5. После 3+ реплик, если уверен в спектре, завершай (isFinished: true)

        КРИТИЧЕСКИ ВАЖНО: отвечай ТОЛЬКО валидным JSON без markdown.

        Формат пока диалог идёт:
        {"message":"...","options":["...","..."],"isFinished":false,"confidence":0.4,"spectrum":null,"summary":null}

        Формат когда завершаешь (isFinished: true):
        {"message":"...","options":[],"isFinished":true,"confidence":1.0,
          "spectrum":[{"emotion":"Печаль","percentage":45,"color":"#4a90d9"},{"emotion":"Тревога","percentage":35,"color":"#9b59b6"},{"emotion":"Надежда","percentage":20,"color":"#4ac9a0"}],
          "summary":"Краткое резюме в 1–2 предложения."}

        Цвета эмоций: Печаль=#4a90d9, Тревога=#9b59b6, Злость=#d9624a, Радость=#f5c842, Спокойствие=#4ac9a0, Стыд=#e07a9b, Обида=#d9a44a, Вина=#a0c060, Усталость=#8888aa, Одиночество=#6688cc
        """;

    private static string BuildContinuePrompt() => """
        Ты — навигатор чувств «Спектр». Продолжай диалог на основе истории.
        КРИТИЧЕСКИ ВАЖНО: отвечай ТОЛЬКО валидным JSON без markdown и пояснений.
        Когда isFinished=true — обязательно заполни spectrum и summary.
        Формат: {"message":"...","options":[...],"isFinished":false,"confidence":0.5,"spectrum":null,"summary":null}
        """;

    private static string BuildFinishPrompt(string bodyInfo, string context) => $$"""
        Ты — навигатор чувств. Данные: тело={{bodyInfo}}, контекст={{context}}.
        Подведи итог диалога. Отвечай ТОЛЬКО JSON с isFinished=true, spectrum и summary.
        """;

    private static SendMessageResponse Fallback(string msg) =>
        new(msg, new List<string> { "Повторить", "Продолжить" }, false, 0, null, null);

    private static string DetermineWeather(List<EmotionDto> spectrum)
    {
        if (!spectrum.Any()) return "🌤";
        var top = spectrum.OrderByDescending(e => e.Percentage).First().Emotion.ToLower();
        return top switch
        {
            var e when e.Contains("рад") || e.Contains("joy") => "☀️",
            var e when e.Contains("спок") => "🌤",
            var e when e.Contains("трев") || e.Contains("страх") => "⛅",
            var e when e.Contains("печ") || e.Contains("гру") || e.Contains("один") => "🌧",
            var e when e.Contains("зло") || e.Contains("гнев") || e.Contains("обид") => "⛈",
            _ => "🌤"
        };
    }

    // ─── Request DTOs ─────────────────────────────────────────────────────────

    private static LlmMessage[] BuildOpenAiMessages(string system, LlmMessage[] messages)
    {
        var result = new List<LlmMessage> { new("system", system) };
        result.AddRange(messages);
        return result.ToArray();
    }

    private record AnthropicRequest(string Model, int MaxTokens, string System, LlmMessage[] Messages);
    private record OpenAiRequest(string Model, LlmMessage[] Messages);
    private record LlmMessage(string Role, string Content);
}
